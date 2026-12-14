package game

import "core:fmt"
import "core:net"
import "core:strconv"
import "core:strings"

Client :: struct {
	is_active:       bool,
	sock:            net.TCP_Socket,
	buf:             strings.Builder,
	room_id:         i32, // -1 if in lobby
	is_partner_here: bool,
	last_error:      string,
}

start_network_client :: proc(client: ^Client, endpoint := "127.0.0.1:4644") -> bool {
	if client.is_active do stop_network_client(client)

	sock, err := net.dial_tcp_from_hostname_and_port_string(endpoint)
	if err != nil {
		client.last_error = "Could not reach server"
		fmt.eprintln("Network connect failed:", err)
		return false
	}

	net.set_blocking(sock, false)
	net.set_option(sock, .TCP_Nodelay, true)

	client.is_active = true
	client.sock = sock
	client.buf = strings.builder_make()
	client.room_id = -1
	client.is_partner_here = false
	client.last_error = ""
	return true
}

stop_network_client :: proc(client: ^Client) {
	if !client.is_active do return
	net.close(client.sock)
	strings.builder_destroy(&client.buf)
	client^ = Client {
		room_id = -1,
	}
}

host_room :: proc(client: ^Client) {
	net_send_line(client, "HOST")
}

connect_room :: proc(client: ^Client, id: i32) {
	net_send_line(client, fmt.tprintf("JOIN %d", id))
}

send_action :: proc(client: ^Client, action: Action) {
	net_send_line(client, fmt.tprintf("ACTION %d", i32(action)))
}

send_restart :: proc(client: ^Client) {
	if !client.is_active || client.room_id == -1 do return
	net_send_line(client, "RESTART")
}

send_ping :: proc(client: ^Client, pos: Coord) {
	if !client.is_active || client.room_id == -1 do return
	net_send_line(client, fmt.tprintf("PONG"))
}

net_send_line :: proc(client: ^Client, msg: string) {
	if !client.is_active do return
	line := fmt.tprintf("%s\n", msg)
	_, err := net.send_tcp(client.sock, transmute([]u8)line)
	if err != nil {
		client.last_error = "Connection lost"
		stop_network_client(client)
	}
}

network_update :: proc(state: ^GameState) {
	client := &state.client
	if !client.is_active do return

	tmp: [1024]u8
	for {
		n, err := net.recv_tcp(client.sock, tmp[:])
		if n > 0 {
			strings.write_bytes(&client.buf, tmp[:n])
		}
		if err != nil {
			if err != net.TCP_Recv_Error.Would_Block {
				client.last_error = "Disconnected from server"
				stop_network_client(client)
				return
			}
			break
		}
		if n == 0 {
			client.last_error = "Server closed connection"
			stop_network_client(client)
			return
		}
	}

	// Process complete '\n'-delimited packets
	full := strings.to_string(client.buf)
	last_nl := strings.last_index_byte(full, '\n')
	if last_nl == -1 do return

	lines := strings.split(full[:last_nl], "\n", context.temp_allocator)
	rem := strings.clone(full[last_nl + 1:], context.temp_allocator)
	strings.builder_reset(&client.buf)
	strings.write_string(&client.buf, rem)

	for raw in lines {
		line := strings.trim_space(raw)
		if len(line) > 0 {
			handle_packet(client, state, line)
		}
	}
}

@(private = "file")
handle_packet :: proc(client: ^Client, state: ^GameState, line: string) {
	parts := strings.split(line, " ", context.temp_allocator)
	if len(parts) == 0 do return

	switch parts[0] {
	// Server response to HOST or JOIN: "ROOM <id>"
	case "ROOM":
		if len(parts) < 2 do return
		if id, ok := strconv.parse_int(parts[1]); ok {
			client.room_id = i32(id)
		}
		state.gameplay_state.mode = .ONLINE
	}
}
