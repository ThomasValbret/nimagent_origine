"""nimagent Python client — HTTP gateway for the Nim agent SDK.

Usage:
    import nimagent
    client = nimagent.Client("http://localhost:8765")
    result = client.chat(provider="openai", model="gpt-4o-mini", prompt="Hello")
"""
import requests


class Client:
    def __init__(self, base_url="http://localhost:8765"):
        self.base_url = base_url.rstrip("/")

    def chat(self, prompt: str, provider: str = "openai", model: str = "gpt-4o-mini", api_key: str = "") -> str:
        resp = requests.post(f"{self.base_url}/agent/chat", json={
            "provider": provider, "model": model, "prompt": prompt, "apiKey": api_key
        })
        return resp.json()["response"]

    def run(self, prompt: str, provider: str = "openai", model: str = "gpt-4o-mini", api_key: str = "", tools=None) -> dict:
        resp = requests.post(f"{self.base_url}/agent/run", json={
            "provider": provider, "model": model, "prompt": prompt, "apiKey": api_key, "tools": tools or []
        })
        return resp.json()

    def health(self) -> dict:
        return requests.get(f"{self.base_url}/health").json()

    def list_tools(self) -> list:
        return requests.post(f"{self.base_url}/tools/list", json={}).json()["tools"]
