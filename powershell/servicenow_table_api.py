"""
ServiceNow Table REST API Helper
--------------------------------
Queries open catalog tasks (sc_task) and posts structured Work Notes.
Requires environment variables: SNOW_INSTANCE, SNOW_USER, SNOW_PASSWORD
"""

import os
import sys
import requests


class ServiceNowClient:
    def __init__(self, instance: str, username: str, password: str, timeout: int = 30):
        self.base_url = f"https://{instance}.service-now.com/api/now/table"
        self.auth = (username, password)
        self.timeout = timeout
        self.headers = {
            "Accept": "application/json",
            "Content-Type": "application/json",
        }

    def get_open_tasks(self, table: str = "sc_task", limit: int = 10) -> list[dict]:
        """Fetch active tasks ordered by creation date."""
        url = f"{self.base_url}/{table}"
        params = {
            "sysparm_query": "active=true^ORDERBYDESCsys_created_on",
            "sysparm_fields": "sys_id,number,short_description,state",
            "sysparm_limit": limit,
        }
        response = requests.get(
            url, auth=self.auth, headers=self.headers, params=params, timeout=self.timeout
        )
        response.raise_for_status()
        return response.json().get("result", [])

    def add_work_note(self, sys_id: str, note: str, table: str = "sc_task") -> dict:
        """Append a work note to a specific task record."""
        url = f"{self.base_url}/{table}/{sys_id}"
        payload = {"work_notes": note}
        response = requests.patch(
            url, auth=self.auth, headers=self.headers, json=payload, timeout=self.timeout
        )
        response.raise_for_status()
        return response.json().get("result", {})


def main():
    instance = os.getenv("SNOW_INSTANCE")
    username = os.getenv("SNOW_USER")
    password = os.getenv("SNOW_PASSWORD")

    if not all([instance, username, password]):
        print("Error: Set SNOW_INSTANCE, SNOW_USER, and SNOW_PASSWORD environment variables.")
        sys.exit(1)

    client = ServiceNowClient(instance, username, password)
    try:
        tasks = client.get_open_tasks(limit=5)
        for task in tasks:
            print(f"{task['number']} | State: {task['state']} | {task['short_description']}")
    except requests.RequestException as exc:
        print(f"ServiceNow API request failed: {exc}")
        sys.exit(1)


if __name__ == "__main__":
    main()
