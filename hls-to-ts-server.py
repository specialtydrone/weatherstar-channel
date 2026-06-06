#!/usr/bin/env python3
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HLS_URL = "http://127.0.0.1:8091/weather.m3u8"
HOST = "0.0.0.0"
PORT = 8092

class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def do_HEAD(self):
        if self.path not in ("/weather.ts", "/"):
            self.send_response(404)
            self.end_headers()
            return

        self.send_response(200)
        self.send_header("Content-Type", "video/MP2T")
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate")
        self.send_header("Pragma", "no-cache")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.end_headers()

    def do_GET(self):
        if self.path not in ("/weather.ts", "/"):
            self.send_response(404)
            self.end_headers()
            return

        self.protocol_version = "HTTP/1.1"
        self.send_response(200)
        self.send_header("Content-Type", "video/MP2T")
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate")
        self.send_header("Pragma", "no-cache")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Transfer-Encoding", "chunked")
        self.end_headers()

        cmd = [
            "ffmpeg",
            "-loglevel", "error",
            "-re",
            "-i", HLS_URL,
            "-c", "copy",
            "-f", "mpegts",
            "pipe:1",
        ]

        print(f"{self.client_address[0]} - starting ffmpeg remux", flush=True)
        proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)

        try:
            while True:
                chunk = proc.stdout.read(64 * 1024)
                if not chunk:
                    break
                size = ("%X\r\n" % len(chunk)).encode("ascii")
                self.wfile.write(size)
                self.wfile.write(chunk)
                self.wfile.write(b"\r\n")
                self.wfile.flush()
        except (BrokenPipeError, ConnectionResetError) as e:
            print(f"{self.client_address[0]} - client disconnected: {e}", flush=True)
        finally:
            proc.kill()
            rc = proc.wait()
            err = proc.stderr.read().decode("utf-8", errors="replace").strip()
            print(f"{self.client_address[0]} - ffmpeg exited rc={rc}", flush=True)
            if err:
                print(f"{self.client_address[0]} - ffmpeg stderr:\n{err[-2000:]}", flush=True)

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args), flush=True)

if __name__ == "__main__":
    print(f"HLS-to-TS server listening on {HOST}:{PORT}")
    ThreadingHTTPServer((HOST, PORT), Handler).serve_forever()
