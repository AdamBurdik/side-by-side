#+build !js
package game

import "core:fmt"
import "core:net"
import "core:strings"

Platform_Net :: struct {
	sock:        net.TCP_Socket,
	recv_buf:    strings.Builder,
	send_buf:    strings.Builder,
	send_offset: int,
}

platform_net_connect :: proc(client: ^Client, endpoint: string) -> bool {
	sock, err := net.dial_tcp_from_hostname_and_port_string(endpoint)
	if err != nil {
		set_client_error(client, "Could not reach server")
		fmt.eprintln("Network connect failed:", err)
		return false
	}

	net.set_blocking(sock, false)
	net.set_option(sock, .TCP_Nodelay, true)

	client.is_active = true
	client.room_id = -1
	client.is_partner_here = false
	client.disconnect_pending = false
	clear_client_error(client)
	client.platform = Platform_Net {
		sock     = sock,
		recv_buf = strings.builder_make(),
		send_buf = strings.builder_make(),
	}
	return true
}

platform_net_close :: proc(client: ^Client) {
	net.close(client.platform.sock)
	strings.builder_destroy(&client.platform.recv_buf)
	strings.builder_destroy(&client.platform.send_buf)
}

flush_tcp_send :: proc(client: ^Client) -> bool {
	p := &client.platform
	for {
		full := strings.to_string(p.send_buf)
		if p.send_offset >= len(full) {
			strings.builder_reset(&p.send_buf)
			p.send_offset = 0
			return true
		}

		remaining := transmute([]u8)full[p.send_offset:]
		n, err := net.send_tcp(p.sock, remaining)
		if n > 0 {
			p.send_offset += n
		}
		if err != nil {
			if err == net.TCP_Send_Error.Would_Block {
				if p.send_offset >= 4096 {
					rem := strings.clone(full[p.send_offset:], context.temp_allocator)
					strings.builder_reset(&p.send_buf)
					strings.write_string(&p.send_buf, rem)
					p.send_offset = 0
				}
				return true
			}
			return false
		}
		if n == 0 {
			if p.send_offset >= 4096 {
				rem := strings.clone(full[p.send_offset:], context.temp_allocator)
				strings.builder_reset(&p.send_buf)
				strings.write_string(&p.send_buf, rem)
				p.send_offset = 0
			}
			return true
		}
	}
}

platform_net_send :: proc(client: ^Client, msg: string) {
	if client.disconnect_pending do return

	strings.write_string(&client.platform.send_buf, msg)
	strings.write_byte(&client.platform.send_buf, '\n')

	if !flush_tcp_send(client) {
		set_client_error(client, "Connection lost")
		client.disconnect_pending = true
	}
}

platform_net_poll :: proc(state: ^GameState) {
	client := &state.client

	if client.disconnect_pending {
		handle_disconnect(
			state,
			client.last_error if len(client.last_error) > 0 else "Connection lost",
		)
		return
	}

	if !flush_tcp_send(client) {
		handle_disconnect(state, "Connection lost")
		return
	}

	tmp: [1024]u8
	for {
		n, err := net.recv_tcp(client.platform.sock, tmp[:])
		if n > 0 {
			strings.write_bytes(&client.platform.recv_buf, tmp[:n])
		}
		if err != nil {
			if err != net.TCP_Recv_Error.Would_Block {
				handle_disconnect(state, "Disconnected from server")
				return
			}
			break
		}
		if n == 0 {
			handle_disconnect(state, "Server closed connection")
			return
		}
	}

	full := strings.to_string(client.platform.recv_buf)
	last_nl := strings.last_index_byte(full, '\n')
	if last_nl == -1 do return

	complete := strings.clone(full[:last_nl], context.temp_allocator)
	rem := strings.clone(full[last_nl + 1:], context.temp_allocator)
	strings.builder_reset(&client.platform.recv_buf)
	strings.write_string(&client.platform.recv_buf, rem)

	for raw in strings.split(complete, "\n", context.temp_allocator) {
		if !client.is_active || client.disconnect_pending do return
		line := strings.trim_space(raw)
		if len(line) > 0 {
			handle_packet(client, state, line)
		}
	}
}