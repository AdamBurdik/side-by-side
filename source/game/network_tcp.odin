#+build !js
package game

import "core:fmt"
import "core:net"
import "core:strings"

Platform_Net :: struct {
	sock: net.TCP_Socket,
	buf:  strings.Builder,
}

platform_net_connect :: proc(client: ^Client, endpoint: string) -> bool {
	sock, err := net.dial_tcp_from_hostname_and_port_string(endpoint)
	if err != nil {
		client.last_error = "Could not reach server"
		fmt.eprintln("Network connect failed:", err)
		return false
	}

	net.set_blocking(sock, false)
	net.set_option(sock, .TCP_Nodelay, true)

	client.is_active = true
	client.room_id = -1
	client.is_partner_here = false
	client.last_error = ""
	client.platform = Platform_Net {
		sock = sock,
		buf  = strings.builder_make(),
	}
	return true
}

platform_net_close :: proc(client: ^Client) {
	net.close(client.platform.sock)
	strings.builder_destroy(&client.platform.buf)
}

platform_net_send :: proc(client: ^Client, msg: string) {
	line := fmt.tprintf("%s\n", msg)
	if _, err := net.send_tcp(client.platform.sock, transmute([]u8)line); err != nil {
		client.last_error = "Connection lost"
		stop_network_client(client)
	}
}

platform_net_poll :: proc(state: ^GameState) {
	client := &state.client

	tmp: [1024]u8
	for {
		n, err := net.recv_tcp(client.platform.sock, tmp[:])
		if n > 0 {
			strings.write_bytes(&client.platform.buf, tmp[:n])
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

	full := strings.to_string(client.platform.buf)
	last_nl := strings.last_index_byte(full, '\n')
	if last_nl == -1 do return

	lines := strings.split(full[:last_nl], "\n", context.temp_allocator)
	rem := strings.clone(full[last_nl + 1:], context.temp_allocator)
	strings.builder_reset(&client.platform.buf)
	strings.write_string(&client.platform.buf, rem)

	for raw in lines {
		line := strings.trim_space(raw)
		if len(line) > 0 {
			handle_packet(client, state, line)
		}
	}
}
