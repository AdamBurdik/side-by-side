#+build js
package game

import "core:c"
import "core:fmt"
import "core:log"
import "core:strings"

Platform_Net :: struct {}

foreign _ {
	emscripten_run_script :: proc "c" (script: cstring) ---
	emscripten_run_script_int :: proc "c" (script: cstring) -> c.int ---
	emscripten_run_script_string :: proc "c" (script: cstring) -> cstring ---
}

platform_net_connect :: proc(client: ^Client, endpoint: string) -> bool {
	cmd := fmt.ctprintf("window._wsClosed = false; window.js_ws_connect(%q)", endpoint)
	emscripten_run_script(cmd)
	client.is_active = true
	client.room_id = -1
	client.is_partner_here = false
	client.disconnect_pending = false
	clear_client_error(client)
	return true
}

platform_net_close :: proc(client: ^Client) {
	emscripten_run_script("window.js_ws_close()")
}

platform_net_send :: proc(client: ^Client, msg: string) {
	if client.disconnect_pending do return
	cmd := fmt.ctprintf("window.js_ws_send(%q)", msg)
	log.debugf("Sending message over network: %s", msg)
	emscripten_run_script(cmd)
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

	for client.is_active &&
	    !client.disconnect_pending &&
	    emscripten_run_script_int("window._wsQueue ? window._wsQueue.length : 0") > 0 {
		raw := emscripten_run_script_string("window._wsQueue.shift()")
		if raw == nil do continue
		line := strings.trim_space(string(raw))
		if len(line) > 0 {
			handle_packet(client, state, line)
		}
	}

	if client.is_active && emscripten_run_script_int("window._wsClosed ? 1 : 0") != 0 {
		handle_disconnect(state, "Disconnected from server")
		return
	}
}
