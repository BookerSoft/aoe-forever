import asyncio, json, hashlib, sys
async def client(login):
    r, w = await asyncio.open_connection('127.0.0.1', 8002)
    async def send(m): w.write((json.dumps(m)+"\n").encode()); await w.drain()
    async def recv_until(cmd, t=8):
        while True:
            line = await asyncio.wait_for(r.readline(), t)
            m = json.loads(line); print(login, "<-", m.get("command"), {k:m[k] for k in list(m)[:6] if k!="command"} if m.get("command") in (cmd,"notice","authentication_failed","welcome","game_info","game_launch") else "")
            if m.get("command") == cmd: return m
    await send({"command":"ask_session","version":"0.0.0","user_agent":"aoe-smoke"})
    await recv_until("session")
    await send({"command":"hello","login":login,"password":hashlib.sha256(b"ananab").hexdigest(),"unique_id":"x"})
    await recv_until("welcome")
    return r,w,send,recv_until
async def main():
    r,w,send,recv = await client("Host")
    await send({"command":"game_host","title":"Smoke test","mod":"ror","mapname":"Continental","visibility":"public","password":None})
    m = await recv("game_launch")
    print("LAUNCH:", m)
asyncio.run(main())
