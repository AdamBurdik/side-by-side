#+build !js
package game

import "core:os"

get_default_endpoint :: proc() -> string {
	if env, ok := os.lookup_env("SIDE_BY_SIDE_TCP_ADDRESS", context.temp_allocator);
	   ok && len(env) > 0 {
		return env
	}
	return DEFAULT_TCP_ENDPOINT
}
