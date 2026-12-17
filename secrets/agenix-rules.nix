let
  jervw = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBDbHGOAvDf6oXvhsHFiSQjn8m0tSP7JP2XJUNI2JDnm";
  loki = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEz5w0gKYQ+Tfj9k0oCLSu4+Ykg57IdS0ruDqN5zLrIC";
  thor = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM/pd5zQYAXuve8QVj6947m/OTfj3O36Czx6/GUpD1BN";
  fenrir = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDOAj0+XMWCCv/FyM8Y3qh9yfkXn83l+MI7CKeXCSm2d";

  users = [jervw];
  systems = [loki thor fenrir];
in {
  "cloudflare.age".publicKeys = users ++ systems;
  "beszel-agent.age".publicKeys = users ++ systems;
  "beszel-hub-key.age".publicKeys = users ++ [thor];
  "discord-free-game.age".publicKeys = users ++ systems;
  "tailscale.age".publicKeys = users ++ systems;
  "openai-karakeep.age".publicKeys = users ++ systems;
  "tinyauth-env.age".publicKeys = users ++ systems;
  "pocket-id.age".publicKeys = users ++ systems;
  "gluetun.age".publicKeys = users ++ systems;
  "gluetun-slskd.age".publicKeys = users ++ [thor];
  "gluetun-slskd-auth.age".publicKeys = users ++ [thor];
  "slskd.age".publicKeys = users ++ [thor];
  "mcp-context7.age".publicKeys = users ++ systems;
  "mcp-github.age".publicKeys = users ++ systems;
  "restic-htpasswd.age".publicKeys = users ++ [thor];
  "restic-loki.age".publicKeys = users ++ [loki thor];
  "restic-thor.age".publicKeys = users ++ [thor];
  "restic-fenrir.age".publicKeys = users ++ [fenrir thor];
  "nixpkgs-webhook.age".publicKeys = users ++ systems;
  "nix-access-tokens.age".publicKeys = users ++ systems;
  "dawarich-env.age".publicKeys = users ++ systems;
  "syncthing.age".publicKeys = users ++ systems;
  "sparkyfitness-env.age".publicKeys = users ++ [thor];
  "zennotes-auth-token.age".publicKeys = users ++ [thor];
  "radicale-htpasswd.age".publicKeys = users ++ [thor];
  "radicale-jervw.age".publicKeys = users ++ systems;
  "zennotes-mcp-claude.age".publicKeys = users;
  "cloudflared-zennotes.age".publicKeys = users ++ [thor];
  "claude-rc-github-token.age".publicKeys = users ++ [thor];
  "claude-rc-ssh-key.age".publicKeys = users ++ [thor];
}
