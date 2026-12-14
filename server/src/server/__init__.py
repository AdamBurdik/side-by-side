import asyncio
import random
import socket

HOST = "0.0.0.0"
PORT = 4644

rooms: dict[int, list[asyncio.StreamWriter]] = {}


def send_line(writer: asyncio.StreamWriter, msg: str) -> None:
    if not writer.is_closing():
        writer.write(f"{msg}\n".encode())


def gen_room_id() -> int:
    while True:
        room_id = random.randint(1000, 9999)
        if room_id not in rooms:
            return room_id


async def handle_client(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
    sock = writer.get_extra_info("socket")
    if sock is not None:
        sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)

    addr = writer.get_extra_info("peername")
    room_id: int | None = None
    print(f"[+] Connected: {addr}")

    try:
        while raw := await reader.readline():
            line = raw.decode(errors="ignore").strip()
            if not line:
                continue

            if line == "HOST" and room_id is None:
                room_id = gen_room_id()
                rooms[room_id] = [writer]
                send_line(writer, f"ROOM {room_id}")
                await writer.drain()
                print(f"[ROOM] Created {room_id} by {addr}")

            elif line.startswith("JOIN ") and room_id is None:
                parts = line.split(maxsplit=1)
                if len(parts) < 2 or not parts[1].isdigit():
                    send_line(writer, "ERR INVALID_ID")
                    await writer.drain()
                    continue

                target_id = int(parts[1])
                peers = rooms.get(target_id)
                if peers is None or len(peers) >= 2:
                    send_line(writer, "ERR ROOM_UNAVAILABLE")
                    await writer.drain()
                    continue

                peers.append(writer)
                room_id = target_id
                send_line(writer, f"ROOM {room_id} 2")
                send_line(peers[0], "PARTNER_JOINED")
                await asyncio.gather(writer.drain(), peers[0].drain())
                print(f"[ROOM] {addr} joined {room_id}")

            elif room_id is not None:
                for peer in rooms.get(room_id, ()):
                    if peer is not writer:
                        send_line(peer, line)
                        await peer.drain()

    except (ConnectionResetError, BrokenPipeError):
        pass
    finally:
        if room_id is not None and room_id in rooms:
            peers = rooms.pop(room_id)
            for peer in peers:
                if peer is not writer:
                    send_line(peer, "PARTNER_LEFT")
                    try:
                        await peer.drain()
                    except Exception:
                        pass
            print(f"[ROOM] Closed {room_id}")

        writer.close()
        try:
            await writer.wait_closed()
        except Exception:
            pass
        print(f"[-] Disconnected: {addr}")


async def serve() -> None:
    server = await asyncio.start_server(handle_client, HOST, PORT)
    print(f"Side by Side relay server listening on {HOST}:{PORT}")
    async with server:
        await server.serve_forever()


def main() -> None:
    try:
        asyncio.run(serve())
    except KeyboardInterrupt:
        print("\nServer stopped.")


if __name__ == "__main__":
    main()
