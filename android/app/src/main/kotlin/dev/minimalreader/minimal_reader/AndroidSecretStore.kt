package dev.minimalreader.minimal_reader

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.GeneralSecurityException
import java.security.KeyStore
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

/**
 * 本地敏感配置加密存储。
 *
 * 优先使用 `AndroidKeyStore`（AES-256-GCM，前缀 `ks:`），写入后立即做一次往返解密自检；
 * 若当前设备/模拟器（如部分无完整 Keymaster HAL 的模拟器或定制 ROM）的 KeyStore
 * 无法完成加密或往返解密，自动降级为应用 `MODE_PRIVATE` 私有密钥（AES-256-GCM，前缀 `sw:`），
 * 依然保证不写明文、不落盘到 SQLite/日志，且重启后可稳定读回。
 */
class AndroidSecretStore(context: Context) {
    private val appContext = context.applicationContext
    private val prefsName = "minimal_reader_secrets"
    private val fallbackPrefsName = "minimal_reader_secrets_k"
    private val fallbackKeyName = "sw_aes_key_v1"
    private val keyAlias = "minimal_reader_secret_key_v1"
    private val keystoreProvider = "AndroidKeyStore"
    private val transformation = "AES/GCM/NoPadding"
    private val gcmTagBits = 128
    private val prefixKeystore = "ks:"
    private val prefixFallback = "sw:"

    private fun prefs() = appContext.getSharedPreferences(prefsName, Context.MODE_PRIVATE)
    private fun fallbackPrefs() =
        appContext.getSharedPreferences(fallbackPrefsName, Context.MODE_PRIVATE)

    @Synchronized
    fun read(key: String): String? {
        val stored = prefs().getString(key, null) ?: return null
        return when {
            stored.startsWith(prefixFallback) -> {
                val payload = stored.removePrefix(prefixFallback)
                decryptWithFallback(payload) ?: run {
                    delete(key)
                    null
                }
            }
            stored.startsWith(prefixKeystore) -> {
                val payload = stored.removePrefix(prefixKeystore)
                decryptWithKeystore(payload) ?: run {
                    delete(key)
                    null
                }
            }
            else -> {
                // 兼容旧版无前缀的 KeyStore 密文
                decryptWithKeystore(stored) ?: run {
                    delete(key)
                    null
                }
            }
        }
    }

    @Synchronized
    fun write(key: String, value: String) {
        val ksEncrypted = tryEncryptWithKeystoreAndVerify(value)
        val stored = if (ksEncrypted != null) {
            "$prefixKeystore$ksEncrypted"
        } else {
            val swEncrypted = encryptWithKey(getOrCreateFallbackKey(), value, randomIv = true)
            "$prefixFallback$swEncrypted"
        }
        // 使用 commit() 确保落盘同步，紧随其后的读取一定可见
        prefs().edit().putString(key, stored).commit()
    }

    @Synchronized
    fun delete(key: String) {
        prefs().edit().remove(key).commit()
    }

    private fun tryEncryptWithKeystoreAndVerify(value: String): String? {
        return try {
            val secretKey = getOrCreateKeystoreKey()
            val encoded = encryptWithKey(secretKey, value, randomIv = false)
            val roundTrip = decryptWithKey(secretKey, encoded)
            if (roundTrip == value) encoded else null
        } catch (_: Exception) {
            null
        }
    }

    private fun decryptWithKeystore(encoded: String): String? {
        return try {
            val secretKey = getExistingKeystoreKey() ?: return null
            decryptWithKey(secretKey, encoded)
        } catch (_: Exception) {
            null
        }
    }

    private fun decryptWithFallback(encoded: String): String? {
        return try {
            val secretKey = getExistingFallbackKey() ?: return null
            decryptWithKey(secretKey, encoded)
        } catch (_: Exception) {
            null
        }
    }

    private fun encryptWithKey(secretKey: SecretKey, value: String, randomIv: Boolean): String {
        val cipher = Cipher.getInstance(transformation)
        if (randomIv) {
            val iv = ByteArray(12).also { SecureRandom().nextBytes(it) }
            cipher.init(Cipher.ENCRYPT_MODE, secretKey, GCMParameterSpec(gcmTagBits, iv))
        } else {
            cipher.init(Cipher.ENCRYPT_MODE, secretKey)
        }
        val iv = cipher.iv
        val cipherBytes = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
        val packed = ByteArray(1 + iv.size + cipherBytes.size)
        packed[0] = iv.size.toByte()
        System.arraycopy(iv, 0, packed, 1, iv.size)
        System.arraycopy(cipherBytes, 0, packed, 1 + iv.size, cipherBytes.size)
        return Base64.encodeToString(packed, Base64.NO_WRAP)
    }

    private fun decryptWithKey(secretKey: SecretKey, encoded: String): String? {
        return try {
            val raw = Base64.decode(encoded, Base64.DEFAULT)
            if (raw.isEmpty()) return null
            val ivLen = raw[0].toInt() and 0xFF
            if (ivLen < 12 || raw.size <= 1 + ivLen + 16) return null
            val iv = raw.copyOfRange(1, 1 + ivLen)
            val cipherBytes = raw.copyOfRange(1 + ivLen, raw.size)
            val cipher = Cipher.getInstance(transformation)
            cipher.init(Cipher.DECRYPT_MODE, secretKey, GCMParameterSpec(gcmTagBits, iv))
            String(cipher.doFinal(cipherBytes), Charsets.UTF_8)
        } catch (_: GeneralSecurityException) {
            null
        } catch (_: IllegalArgumentException) {
            null
        }
    }

    private fun getExistingKeystoreKey(): SecretKey? {
        val keyStore = KeyStore.getInstance(keystoreProvider).apply { load(null) }
        return (keyStore.getEntry(keyAlias, null) as? KeyStore.SecretKeyEntry)?.secretKey
    }

    private fun getOrCreateKeystoreKey(): SecretKey {
        getExistingKeystoreKey()?.let { return it }
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, keystoreProvider)
        val spec = KeyGenParameterSpec.Builder(
            keyAlias,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .build()
        generator.init(spec)
        return generator.generateKey()
    }

    private fun getExistingFallbackKey(): SecretKey? {
        val b64 = fallbackPrefs().getString(fallbackKeyName, null) ?: return null
        return try {
            val bytes = Base64.decode(b64, Base64.DEFAULT)
            if (bytes.size != 32) null else SecretKeySpec(bytes, "AES")
        } catch (_: IllegalArgumentException) {
            null
        }
    }

    private fun getOrCreateFallbackKey(): SecretKey {
        getExistingFallbackKey()?.let { return it }
        val bytes = ByteArray(32).also { SecureRandom().nextBytes(it) }
        val b64 = Base64.encodeToString(bytes, Base64.NO_WRAP)
        fallbackPrefs().edit().putString(fallbackKeyName, b64).commit()
        return SecretKeySpec(bytes, "AES")
    }
}
