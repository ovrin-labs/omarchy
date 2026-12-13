#!/usr/bin/env python3
"""One request, one response. Local installed plugins only; no daemon or polling."""
import json
import subprocess
import sys

SELF = "ovrin.plugin-manager"
SECTIONS = ("left", "centerBegin", "center", "centerEnd", "right")


def run(argv):
    result = subprocess.run(argv, capture_output=True, text=True, timeout=8)
    if result.returncode:
        raise RuntimeError((result.stderr or result.stdout).strip() or "Command failed")
    return result.stdout.strip()


def ipc(method, *args):
    return run(["omarchy-shell", "shell", method, *args])


def states():
    rows = json.loads(ipc("listPlugins"))
    if not isinstance(rows, list):
        raise ValueError("The shell returned an invalid plugin list")
    return rows


def snapshot():
    rows = states()
    config = json.loads(ipc("listShellConfig"))
    catalog = {p["id"]: p for p in json.loads(run(["omarchy-plugin-catalog"]))}
    layout = config.get("bar", {}).get("layout", {})
    for row in rows:
        meta = catalog.get(row["id"], {})
        row.update(
            description=meta.get("description", ""),
            sourceDir=meta.get("sourceDir", ""),
            section="",
            position=-1,
            sectionSize=0,
        )
        for section in SECTIONS:
            entries = layout.get(section, [])
            for index, entry in enumerate(entries):
                if (entry.get("id") if isinstance(entry, dict) else entry) == row["id"]:
                    row.update(section=section, position=index, sectionSize=len(entries))
                    break
        row["protected"] = row["id"] == SELF or not row.get("canDisable", True)
    return {"plugins": rows}


def handle(request):
    action = request.get("action", "list")
    if action == "list":
        return snapshot()
    if action not in ("enable", "disable", "move"):
        raise ValueError("Unsupported action")
    plugin_id = request.get("id")
    row = next((p for p in states() if p["id"] == plugin_id), None)
    if row is None:
        raise ValueError("Plugin is no longer installed. Refresh the list.")
    if plugin_id == SELF or not row.get("canDisable", True):
        raise ValueError("This plugin is managed by the shell.")
    if action == "enable":
        result = ipc("enablePlugin", plugin_id, "{}")
    elif action == "disable":
        result = ipc("setPluginEnabled", plugin_id, "false")
    else:
        section = request.get("section")
        index = request.get("index")
        if section not in SECTIONS or "bar-widget" not in row.get("kinds", []) or not row.get("enabled"):
            raise ValueError("Choose an enabled bar widget and a valid section.")
        placement = {"section": section}
        if index is not None:
            if type(index) is not int or index < 0:
                raise ValueError("Invalid bar position")
            placement["index"] = index
        result = ipc("moveBarWidget", plugin_id, json.dumps(placement))
    if result != "ok":
        raise RuntimeError(result or "The shell did not apply the change")
    try:
        response = snapshot()
    except Exception as error:
        raise RuntimeError("Change applied, but refresh failed: " + str(error)) from error
    response["message"] = {
        "enable": "Plugin enabled",
        "disable": "Plugin disabled",
        "move": "Bar position updated",
    }[action]
    return response


if __name__ == "__main__":
    try:
        request = json.loads(sys.argv[1])
        if not isinstance(request, dict):
            raise ValueError("Invalid request")
        print(json.dumps(handle(request)))
    except Exception as error:
        print(json.dumps({"error": str(error)}))
        sys.exit(1)
