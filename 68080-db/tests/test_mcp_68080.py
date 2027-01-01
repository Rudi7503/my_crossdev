from concurrent.futures import ThreadPoolExecutor
from http.client import HTTPConnection
import json
import os
from pathlib import Path
import secrets
import subprocess
import sys
import tempfile
import threading
import unittest

import yaml

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "mcp"))
from actions import call
from server import LocalServer, handle


def request(method, **params):
    return dict(jsonrpc="2.0", id=1, method=method, params=params)


class MCPTests(unittest.TestCase):
    def test_stdio(self):
        messages = [request("initialize", protocolVersion="2025-11-25",
                            capabilities={}, clientInfo=dict(name="test", version="1")),
                    dict(jsonrpc="2.0", method="notifications/initialized"),
                    request("tools/list"), request("tools/call", name="kb_stats", arguments={}),
                    request("tools/call", name="kb_create_draft", arguments={})]
        result = subprocess.run([sys.executable, "-B", str(ROOT / "mcp/server.py")],
                                input=b"".join(json.dumps(msg).encode() + b"\n" for msg in messages),
                                capture_output=True, check=True, timeout=30,
                                env=dict(os.environ, KB68080_NO_SYNC="1"))
        init, tools, stats, disabled = map(json.loads, result.stdout.splitlines())
        self.assertIn("tools", init["result"]["capabilities"])
        self.assertEqual(len(tools["result"]["tools"]), 16)
        self.assertGreater(stats["result"]["structuredContent"]["active"], 0)
        self.assertIn("error", disabled)

    def test_tools(self):
        hits = call("kb_search", dict(query="butterfly", core=11350))
        self.assertIn("BP-AMX-011", [x["id"] for x in hits["warnings"]])
        body = call("kb_get", dict(id="BP-AMX-011"))["body"]
        for term in ("BFLYW", "FE098A1D", "FE4BA41D", "FE4D841D", "FE4DE41D",
                     "ApolloOS 9.5", "Apollo-Bit", "0x80000008"):
            self.assertIn(term, body)
        self.assertTrue(call("kb_history", dict(id="BP-MEM-001"))["versions"])
        self.assertTrue(call("kb_conflicts", dict(core=11350))["conflicts"])
        pre = call("kb_preflight", dict(core=11350, board="v4"))
        self.assertTrue(pre["exact_profile_found"])
        self.assertFalse(pre["execution_authorized"])
        self.assertFalse(call("kb_preflight", dict(core=999999, board="v4"))["exact_profile_found"])
        self.assertIn("PACKSSWB", call("kb_sequence", dict(id="AMX-011"))["warning"])

    def test_measurements(self):
        for ident, core, harness in [("FUS-001", 11350, "v5"), ("FUS-001", 12250, "v5"),
                                     ("W6-SPLIT", 12900, "v6"), ("BST-002", 11350, "v6"),
                                     ("MEM-930", 12900, "v5"), ("HUR-057", 11350, "v6")]:
            with self.subTest(id=ident, core=core):
                result = call("kb_measurements", dict(id=ident, core=core, harness=harness, run=1))
                self.assertTrue(result["measurements"], result)
                for row in result["measurements"]:
                    self.assertEqual(row["core"], core)
                    self.assertEqual(len(row["counters"]), 8)
                    self.assertAlmostEqual(sum(row["pipe_percent"]), 100)
                    self.assertGreater(row["ipc"], 0)

    def test_bad_arguments(self):
        for name, args in [("kb_sequence", {"id": "../AGENTS.md"}),
                           ("kb_measurements", {"id": "FUS-*"}),
                           ("kb_search", {"query": "FFT", "limit": True}),
                           ("kb_search", {"query": "FFT", "root": "."}),
                           ("kb_get", {}), ("kb_create_draft", {})]:
            with self.assertRaises(ValueError):
                call(name, args)
        self.assertEqual(handle(b"{")["error"]["code"], -32700)

    def test_inbox(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            inbox = root / "exchange/drafts"
            inbox.mkdir(parents=True)
            params = dict(title="Test", body="Überprüfung", core=12900, board="a6000", source="Test")
            with self.assertRaises(ValueError):
                call("kb_create_draft", dict(params, in_force=True), root=root, drafts=True)
            with ThreadPoolExecutor(4) as pool:
                results = list(pool.map(lambda _: call("kb_create_draft", params, root=root, drafts=True),
                                        range(8)))
            self.assertEqual(len({r["path"] for r in results}), 8)
            for path in inbox.iterdir():
                meta = yaml.safe_load(path.read_text(encoding="utf-8").split("---")[1])
                self.assertEqual(meta["status"], "draft")
                self.assertFalse(meta["in_force"])
            self.assertFalse((root / "knowledge").exists())

    def test_http(self):
        with self.assertRaises(ValueError):
            LocalServer(0, "")
        token = secrets.token_urlsafe(32)
        with LocalServer(0, token, True) as http:
            thread = threading.Thread(target=http.serve_forever, daemon=True)
            thread.start()
            try:
                def post(payload, **headers):
                    client = HTTPConnection("127.0.0.1", http.server_port, timeout=10)
                    try:
                        client.request("POST", "/mcp", json.dumps(payload).encode(),
                                       {"Content-Type": "application/json",
                                        "Accept": "application/json, text/event-stream", **headers})
                        reply = client.getresponse()
                        return reply.status, reply.read()
                    finally:
                        client.close()
                auth = dict(Authorization="Bearer " + token)
                self.assertEqual(post(request("ping"))[0], 401)
                self.assertEqual(post(request("ping"), Authorization="Bearer wrong")[0], 401)
                self.assertEqual(post(request("ping"), Origin="https://invalid.example", **auth)[0], 403)
                self.assertEqual(post(request("ping"), Host="invalid.example", **auth)[0], 403)
                self.assertEqual(post(request("initialize", protocolVersion="2025-11-25"), **auth)[0], 200)
                self.assertEqual(post(dict(jsonrpc="2.0", method="notifications/initialized"), **auth)[0], 202)
                data = json.loads(post(request("tools/list"), **auth)[1])
                self.assertEqual(len(data["result"]["tools"]), 17)
                data = json.loads(post(request("tools/call", name="kb_stats"), **auth)[1])
                self.assertGreater(data["result"]["structuredContent"]["ids"], 0)
            finally:
                http.shutdown()
                thread.join()


if __name__ == "__main__":
    unittest.main()
