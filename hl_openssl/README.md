# hl_openssl

Dynamic OpenSSL 3+ `libcrypto` (`EVP_*`) binding for H, loaded at runtime via `std/ffi`.

`hl_openssl` contains zero vendored C code and requires no mandatory `-lcrypto` link flag. At runtime it probes:

- Linux / FreeBSD: `libcrypto.so.3`, `libcrypto.so`
- macOS: `/opt/homebrew/opt/openssl@3/lib/libcrypto.3.dylib`, `/usr/local/opt/openssl@3/lib/libcrypto.3.dylib`, `libcrypto.3.dylib`
- Windows: `libcrypto-3-x64.dll`, `libcrypto-3.dll`

This package does **not** certify FIPS compliance on its own. Cryptographic operations are FIPS-compliant only if the host OpenSSL library is itself configured and operating in FIPS mode.

## API Overview

- Probes and utilities:
  - `is_available() -> Bool`
  - `version_string() -> Result[String, String]`
  - `has_pqc() -> Bool` (checks loaded `libcrypto` for `ML-DSA-87` and `ML-KEM-1024` support, OpenSSL 3.5+)
  - `secure_zero(buf: Slice[U8]) -> Void` (`@[nogc]`, volatile byte stores)
  - `ct_equal(a: Slice[U8], b: Slice[U8]) -> Result[Bool, String]` (`CRYPTO_memcmp`)
  - `rand_bytes(n: Usize) -> Result[Array[U8], String]` (`RAND_bytes`)
- Digests (`EVP_MD_fetch` + `EVP_MD_CTX`):
  - `sha256`, `sha384`, `sha512`, `sha3_256`, `sha3_512`
- MAC and KDFs:
  - `hmac_sha256`, `hmac_sha384`, `hmac_sha512` (`HMAC`)
  - `pbkdf2_hmac_sha256`, `pbkdf2_hmac_sha512` (`PKCS5_PBKDF2_HMAC`)
  - `hkdf_sha256`, `hkdf_sha384` (`EVP_KDF_fetch("HKDF")`; enforces OpenSSL's 1024-byte `info` limit)
- AEAD:
  - `aes256_gcm_encrypt(key, nonce, aad, plaintext) -> Result[AesGcmSealed, String]` (32-byte key, 12-byte nonce, 16-byte tag)
  - `aes256_gcm_decrypt(key, nonce, aad, ciphertext, tag) -> Result[Array[U8], String]` (zeroizes plaintext buffer on any error or authentication failure)
- Asymmetric signatures:
  - `ed25519_keygen`, `ed25519_sign`, `ed25519_verify` (raw 32-byte keys, 64-byte signatures)
  - `p384_keygen`, `p384_sign`, `p384_verify` (SPKI DER public key, PKCS#8 DER private key, SHA-384, DER signatures; verifies curve is `P-384`/`secp384r1`)
- Post-quantum algorithms (OpenSSL 3.5+; fail gracefully on OpenSSL 3.0–3.4):
  - `mldsa87_keygen`, `mldsa87_sign`, `mldsa87_verify` (2592-byte pub, 4896-byte priv, 4627-byte sig)
  - `mlkem1024_keygen`, `mlkem1024_encaps`, `mlkem1024_decaps` (1568-byte pub, 3168-byte priv, 1568-byte ciphertext, 32-byte shared secret)

Types: `AesGcmSealed` (`ciphertext`, `tag`), `KeyPair` (`public_key`, `private_key`), and `KemEncapsulation` (`ciphertext`, `shared_secret`).

## Building & Testing

```sh
make build
make test
```

## License

Apache-2.0 — see [LICENSE](LICENSE).
