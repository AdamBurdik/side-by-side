import asyncio
import base64
import hashlib
import random
import socket
import struct
from dataclasses import dataclass

HOST = "0.0.0.0"
TCP_PORT = 4644
WS_PORT = 4645
WS_GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"


@dataclass(eq=False)
class ClientConn:
    reader: asyncio.StreamReader
    writer: asyncio.StreamWriter
    is_ws: bool = False


rooms: dict[int, list[ClientConn]] = {}


def gen_room_id() -> int:
    while True:
        room_id = random.randint(1000, 9999)
        if room_id not in rooms:
            return room_id


def encode_ws_frame(text: str) -> bytes:
    payload = text.encode()
    length = len(payload)
    if length < 126:
        header = bytes([0x81, length])
    elif length < 65536:
        header = struct.pack("!BBH", 0x81, 126, length)
    else:
        header = struct.pack("!BBQ", 0x81, 127, length)
    return header + payload


async def send_msg(conn: ClientConn, msg: str) -> None:
    if conn.writer.is_closing():
        return
    if conn.is_ws:
        conn.writer.write(encode_ws_frame(msg))
    else:
        conn.writer.write(f"{msg}\n".encode())
    await conn.writer.drain()


async def read_ws_message(reader: asyncio.StreamReader) -> str | None:
    while True:
        try:
            header = await reader.readexactly(2)
        except asyncio.IncompleteReadError:
            return None

        opcode = header[0] & 0x0F
        masked = (header[1] & 0x80) != 0
        length = header[1] & 0x7F

        if length == 126:
            length = struct.unpack("!H", await reader.readexactly(2))[0]
        elif length == 127:
            length = struct.unpack("!Q", await reader.readexactly(8))[0]

        mask_key = await reader.readexactly(4) if masked else b""
        payload = bytearray(await reader.readexactly(length))

        if masked:
            for i in range(length):
                payload[i] ^= mask_key[i % 4]

        if opcode == 0x8:  # Close frame
            return None
        if opcode == 0x1:  # Text frame
            return payload.decode(errors="ignore")


async def perform_ws_handshake(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> bool:
    headers_raw = (await reader.readuntil(b"\r\n\r\n")).decode(errors="ignore")

    ws_key = ""
    for line in headers_raw.split("\r\n"):
        if line.lower().startswith("sec-websocket-key:"):
            ws_key = line.split(":", 1)[1].strip()
            break

    if not ws_key:
        return False

    accept = base64.b64encode(hashlib.sha1((ws_key + WS_GUID).encode()).digest()).decode()
    response = (
        "HTTP/1.1 101 Switching Protocols\r\n"
        "Upgrade: websocket\r\n"
        "Connection: Upgrade\r\n"
        f"Sec-WebSocket-Accept: {accept}\r\n\r\n"
    )
    writer.write(response.encode())
    await writer.drain()
    return True


async def read_next_line(conn: ClientConn) -> str | None:
    if conn.is_ws:
        return await read_ws_message(conn.reader)
    raw = await conn.reader.readline()
    return raw.decode(errors="ignore") if raw else None


async def run_session(conn: ClientConn) -> None:
    addr = conn.writer.get_extra_info("peername")
    room_id: int | None = None
    proto = "WS" if conn.is_ws else "TCP"
    print(f"[+] Connected ({proto}): {addr}")

    try:
        while (raw := await read_next_line(conn)) is not None:
            line = raw.strip()
            if not line:
                continue

            print(f"Message received ({proto}): {line}")

            if line == "HOST" and room_id is None:
                room_id = gen_room_id()
                rooms[room_id] = [conn]
                await send_msg(conn, f"ROOM {room_id} A")
                print(f"[ROOM] Created {room_id} by {addr}")

            elif line.startswith("JOIN ") and room_id is None:
                parts = line.split(maxsplit=1)
                if len(parts) < 2 or not parts[1].isdigit():
                    await send_msg(conn, "ERR INVALID_ID")
                    continue

                target_id = int(parts[1])
                peers = rooms.get(target_id)
                print(f"Peers: {peers}")
                if peers is None or len(peers) >= 2:
                    await send_msg(conn, "ERR ROOM_UNAVAILABLE")
                    continue

                peers.append(conn)
                room_id = target_id
                await send_msg(conn, f"ROOM {room_id} B")
                await send_msg(peers[0], "PARTNER_JOINED")
                print(f"[ROOM] {addr} joined {room_id}")

            elif room_id is not None:
                for peer in rooms.get(room_id, ()):
                    if peer is not conn:
                        await send_msg(peer, line)

    except (ConnectionResetError, BrokenPipeError, asyncio.IncompleteReadError):
        pass
    finally:
        if room_id is not None and room_id in rooms:
            peers = rooms[room_id]
            for peer in peers:
                if peer is not conn:
                    try:
                        await send_msg(peer, "PARTNER_LEFT")
                    except Exception:
                        pass

            peers.remove(conn)
            print(f"[ROOM] Player left {room_id}")
            if len(peers) < 1:
                # Delete room
                rooms[room_id] = None
                print(f"[ROOM] Closed {room_id}")
                

        conn.writer.close()
        try:
            await conn.writer.wait_closed()
        except Exception:
            pass
        print(f"[-] Disconnected ({proto}): {addr}")


async def handle_tcp_client(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
    sock = writer.get_extra_info("socket")
    if sock is not None:
        sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
    await run_session(ClientConn(reader=reader, writer=writer, is_ws=False))


async def handle_ws_client(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
    sock = writer.get_extra_info("socket")
    if sock is not None:
        sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
    try:
        if not await perform_ws_handshake(reader, writer):
            writer.close()
            return
    except Exception:
        writer.close()
        return

    await run_session(ClientConn(reader=reader, writer=writer, is_ws=True))


async def serve() -> None:
    tcp_server = await asyncio.start_server(handle_tcp_client, HOST, TCP_PORT)
    ws_server = await asyncio.start_server(handle_ws_client, HOST, WS_PORT)
    print(f"Side by Side relay server listening on TCP {HOST}:{TCP_PORT} and WS {HOST}:{WS_PORT}")
    async with tcp_server, ws_server:
        await asyncio.gather(
            tcp_server.serve_forever(),
            ws_server.serve_forever(),
        )


def main() -> None:
    try:
        asyncio.run(serve())
    except KeyboardInterrupt:
        print("\nServer stopped.")


if __name__ == "__main__":
    main()
