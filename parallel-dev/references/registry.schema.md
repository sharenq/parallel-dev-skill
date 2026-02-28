# Registry Schema (v1)

```json
{
  "projects": {
    "<name>": {
      "path": "/absolute/path/to/repo",
      "repo": "https://github.com/org/repo",
      "ports": { "client": 5173, "server": 8787 },
      "commands": {
        "server": "npm run dev -w server",
        "client": "npm run dev -w client -- --host 0.0.0.0 --port 5173",
        "build": "npm run build",
        "test": "npm test"
      },
      "tunnel": "cloudflared tunnel --url http://localhost:5173",
      "healthUrl": "http://localhost:8787/health"
    }
  },
  "aliases": {
    "你畫我猜": "sketchsprint",
    "ss": "sketchsprint"
  }
}
```
