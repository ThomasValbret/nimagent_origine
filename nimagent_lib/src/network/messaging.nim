## Network Messaging — Encrypted TCP Communication (REAL CRYPTO)
##
## Chiffrement: AES-256-CTR + HMAC-SHA256 via nimcrypto
## Format: iv(16) || ciphertext || hmac(32)
##
## Note: Utilise asyncdispatch. Chronos nécessiterait une adaptation.

when not defined(useChronos):
  import ../utils/async_compat
  import std/[json, strutils, base64]
  import nimcrypto/[sha2, hmac, rijndael, bcmode, sysrand]

  type
    SwarmMessage* = object
      sender*: string
      payload*: JsonNode
      timestamp*: float

    SwarmServer* = ref object
      socket*: AsyncSocket
      port*: int
      messagesReceived*: int
      secretKey*: array[32, byte]  ## Clé AES-256 pré-partagée

  # ─── Crypto helpers ───

  proc encryptAesCtr(key: array[32, byte]; iv: array[16, byte]; plaintext: string): string =
    var ctx: CTR[aes256]
    var cipher = newSeq[byte](plaintext.len)
    ctx.init(key, iv)
    var plainBytes = newSeq[byte](plaintext.len)
    for i in 0..<plaintext.len: plainBytes[i] = byte(plaintext[i])
    ctx.encrypt(plainBytes, cipher)
    ctx.clear()
    result = encode(cipher)

  proc decryptAesCtr(key: array[32, byte]; iv: array[16, byte]; ciphertext: string): string =
    let cipherStr = decode(ciphertext)
    var cipherBytes = newSeq[byte](cipherStr.len)
    for i in 0..<cipherStr.len: cipherBytes[i] = byte(cipherStr[i])
    var ctx: CTR[aes256]
    var plain = newSeq[byte](cipherBytes.len)
    ctx.init(key, iv)
    ctx.decrypt(cipherBytes, plain)
    ctx.clear()
    result = newString(plain.len)
    for i in 0..<plain.len: result[i] = char(plain[i])

  proc hmacSha256(key: array[32, byte]; data: openArray[byte]): array[32, byte] =
    var ctx: HMAC[sha256]
    ctx.init(key)
    ctx.update(data)
    discard ctx.finish(result)
    ctx.clear()

  proc encryptMessage(key: array[32, byte]; plaintext: string): string =
    ## Format: iv(16) || base64(ciphertext) || hmac(32)
    var iv: array[16, byte]
    discard sysrand.randomBytes(iv)
    let cipherB64 = encryptAesCtr(key, iv, plaintext)
    let cipherBytes = decode(cipherB64)
    var payload = newSeq[byte](16 + cipherBytes.len)
    for i in 0..<16: payload[i] = iv[i]
    for i in 0..<cipherBytes.len: payload[16+i] = byte(cipherBytes[i])
    let mac = hmacSha256(key, payload)
    var full = newSeq[byte](payload.len + 32)
    for i in 0..<payload.len: full[i] = payload[i]
    for i in 0..<32: full[payload.len+i] = mac[i]
    result = encode(full)

  proc decryptMessage(key: array[32, byte]; envelope: string): string =
    let full = decode(envelope)
    if full.len < 16 + 32:
      raise newException(ValueError, "Message too short")
    let payloadLen = full.len - 32
    var payload = newSeq[byte](payloadLen)
    for i in 0..<payloadLen: payload[i] = byte(full[i])
    var storedMac: array[32, byte]
    for i in 0..<32: storedMac[i] = byte(full[payloadLen+i])
    let computedMac = hmacSha256(key, payload)
    var macValid = true
    for i in 0..<32:
      if storedMac[i] != computedMac[i]:
        macValid = false
        break
    if not macValid:
      raise newException(ValueError, "MAC verification failed")
    var iv: array[16, byte]
    for i in 0..<16: iv[i] = byte(payload[i])
    var cipherBytes = newSeq[byte](payloadLen - 16)
    for i in 0..<cipherBytes.len: cipherBytes[i] = payload[16+i]
    let cipherB64 = encode(cipherBytes)
    result = decryptAesCtr(key, iv, cipherB64)

  # ─── Server ───

  proc startSwarmServer*(port: int, secretKey: array[32, byte],
                         handler: proc(msg: SwarmMessage): Future[void] {.async, gcsafe.}): Future[SwarmServer] {.async.} =
    let server = newAsyncSocket()
    server.setSockOpt(OptReuseAddr, true)
    server.bindAddr(Port(port))
    server.listen()

    let swarmServer = SwarmServer(socket: server, port: port, messagesReceived: 0, secretKey: secretKey)

    proc serve() {.async.} =
      while true:
        let client = await server.accept()
        try:
          let data = await client.recvLine()
          if data.len > 0:
            let decrypted = decryptMessage(secretKey, data)
            let msgJson = parseJson(decrypted)
            let msg = SwarmMessage(
              sender: msgJson{"sender"}.getStr("unknown"),
              payload: msgJson{"payload"},
              timestamp: msgJson{"timestamp"}.getFloat(0.0)
            )
            swarmServer.messagesReceived += 1
            await handler(msg)
        except Exception as e:
          echo "[MESSAGING] Decryption error: " & e.msg
        client.close()

    asyncCheck serve()
    return swarmServer

  proc sendEncryptedMessage*(host: string, port: int, msg: SwarmMessage,
                             secretKey: array[32, byte]): Future[bool] {.async.} =
    try:
      let socket = newAsyncSocket()
      await socket.connect(host, Port(port))
      let data = $(%*{
        "sender": msg.sender,
        "payload": msg.payload,
        "timestamp": msg.timestamp
      })
      let encrypted = encryptMessage(secretKey, data)
      await socket.send(encrypted & "\n")
      socket.close()
      return true
    except:
      return false

else:
  ## Mode Chronos — stub minimal
  import ../utils/async_compat
  import std/json

  type
    SwarmMessage* = object
      sender*: string
      payload*: JsonNode
      timestamp*: float

    SwarmServer* = ref object
      port*: int
      messagesReceived*: int

  proc startSwarmServer*(port: int, secretKey: array[32, byte],
                         handler: proc(msg: SwarmMessage): Future[void] {.async, gcsafe.}): Future[SwarmServer] {.async.} =
    result = SwarmServer(port: port, messagesReceived: 0)

  proc sendEncryptedMessage*(host: string, port: int, msg: SwarmMessage,
                             secretKey: array[32, byte]): Future[bool] {.async.} =
    return false
