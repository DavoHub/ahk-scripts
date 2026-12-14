import tkinter as tk
import ctypes as ct
import ctypes.wintypes as w
import json
import base64
import hashlib
import threading
import time
import websocket

# =========================
# SETTINGS
# =========================

OBS_HOST = "localhost"
OBS_PORT = 4455
OBS_PASSWORD = "123456"

DOT_SIZE = 24
DOT_X = 18
DOT_Y = 18

# Slower polling to avoid DWM/OBS lag
POLL_SECONDS = 1.0

STARTUP_TEST = 0

# =========================
# WINDOWS API
# =========================

user32 = ct.WinDLL("user32", use_last_error=True)

GWL_EXSTYLE = -20

WS_EX_LAYERED = 0x00080000
WS_EX_TRANSPARENT = 0x00000020
WS_EX_TOPMOST = 0x00000008
WS_EX_TOOLWINDOW = 0x00000080

WDA_EXCLUDEFROMCAPTURE = 0x00000011

GetWindowLongW = user32.GetWindowLongW
GetWindowLongW.argtypes = [w.HWND, ct.c_int]
GetWindowLongW.restype = ct.c_long

SetWindowLongW = user32.SetWindowLongW
SetWindowLongW.argtypes = [w.HWND, ct.c_int, ct.c_long]
SetWindowLongW.restype = ct.c_long

SetWindowDisplayAffinity = user32.SetWindowDisplayAffinity
SetWindowDisplayAffinity.argtypes = [w.HWND, w.DWORD]
SetWindowDisplayAffinity.restype = w.BOOL

GetWindowDisplayAffinity = user32.GetWindowDisplayAffinity
GetWindowDisplayAffinity.argtypes = [w.HWND, ct.POINTER(w.DWORD)]
GetWindowDisplayAffinity.restype = w.BOOL

request_id = 0


def next_request_id():
    global request_id
    request_id += 1
    return str(request_id)


def make_auth(password, salt, challenge):
    secret = base64.b64encode(
        hashlib.sha256((password + salt).encode("utf-8")).digest()
    ).decode("utf-8")

    auth = base64.b64encode(
        hashlib.sha256((secret + challenge).encode("utf-8")).digest()
    ).decode("utf-8")

    return auth


def make_clickthrough(hwnd):
    style = GetWindowLongW(hwnd, GWL_EXSTYLE)
    style |= WS_EX_LAYERED | WS_EX_TRANSPARENT | WS_EX_TOPMOST | WS_EX_TOOLWINDOW
    SetWindowLongW(hwnd, GWL_EXSTYLE, style)


def apply_capture_exclusion(hwnd):
    make_clickthrough(hwnd)

    ok = SetWindowDisplayAffinity(hwnd, WDA_EXCLUDEFROMCAPTURE)
    if not ok:
        return False

    affinity = w.DWORD()
    ok2 = GetWindowDisplayAffinity(hwnd, ct.byref(affinity))
    if not ok2:
        return False

    return affinity.value == WDA_EXCLUDEFROMCAPTURE


# =========================
# OBS WEBSOCKET
# =========================

class OBSClient:
    def __init__(self):
        self.ws = None
        self.connected = False

    def connect(self):
        try:
            self.ws = websocket.create_connection(
                f"ws://{OBS_HOST}:{OBS_PORT}",
                timeout=3
            )

            hello = json.loads(self.ws.recv())
            auth_data = hello.get("d", {}).get("authentication")

            identify_data = {"rpcVersion": 1}

            if auth_data:
                identify_data["authentication"] = make_auth(
                    OBS_PASSWORD,
                    auth_data["salt"],
                    auth_data["challenge"]
                )

            self.ws.send(json.dumps({
                "op": 1,
                "d": identify_data
            }))

            response = json.loads(self.ws.recv())

            if response.get("op") == 2:
                self.connected = True
                return True

        except Exception:
            pass

        self.connected = False
        return False

    def get_recording_status(self):
        if not self.connected:
            if not self.connect():
                return False

        try:
            rid = next_request_id()

            self.ws.send(json.dumps({
                "op": 6,
                "d": {
                    "requestType": "GetRecordStatus",
                    "requestId": rid
                }
            }))

            while True:
                response = json.loads(self.ws.recv())

                if response.get("op") == 7:
                    data = response.get("d", {})
                    if data.get("requestId") == rid:
                        return bool(data.get("responseData", {}).get("outputActive", False))

        except Exception:
            self.connected = False
            return False


# =========================
# OVERLAY
# =========================

class RedDotOverlay:
    def __init__(self):
        self.root = tk.Tk()

        self.root.overrideredirect(True)
        self.root.attributes("-topmost", True)
        self.root.wm_attributes("-transparentcolor", "black")
        self.root.configure(bg="black")

        self.root.geometry(f"{DOT_SIZE}x{DOT_SIZE}+{DOT_X}+{DOT_Y}")

        self.canvas = tk.Canvas(
            self.root,
            width=DOT_SIZE,
            height=DOT_SIZE,
            bg="black",
            highlightthickness=0,
            bd=0
        )
        self.canvas.pack()

        padding = 3
        self.dot = self.canvas.create_oval(
            padding,
            padding,
            DOT_SIZE - padding,
            DOT_SIZE - padding,
            fill="#ff1a1a",
            outline="#ff1a1a",
            width=0
        )

        self.protected = False
        self.visible = False

        if STARTUP_TEST:
            self.show_once("#006eff")
            self.root.after(700, self.protect_window)
            self.root.after(2000, self.hide_once)
        else:
            self.root.withdraw()
            self.root.after(700, self.protect_window)

    def get_real_hwnd(self):
        self.root.update_idletasks()
        self.root.update()
        return int(self.root.frame(), 16)

    def protect_window(self):
        hwnd = self.get_real_hwnd()
        self.protected = apply_capture_exclusion(hwnd)

    def show_once(self, color="#ff1a1a"):
        if not self.protected:
            self.protect_window()

        if self.visible:
            return

        self.canvas.itemconfig(self.dot, fill=color, outline=color)
        self.root.deiconify()
        self.root.attributes("-topmost", True)
        self.visible = True

    def hide_once(self):
        if not self.visible:
            return

        self.root.withdraw()
        self.visible = False

    def run(self):
        self.root.mainloop()


def status_loop(overlay):
    obs = OBSClient()
    last_recording = None

    while True:
        recording = obs.get_recording_status()

        # Only touch the overlay when the state changes
        if recording != last_recording:
            last_recording = recording

            if recording:
                overlay.root.after(0, overlay.show_once)
            else:
                overlay.root.after(0, overlay.hide_once)

        time.sleep(POLL_SECONDS)


overlay = RedDotOverlay()

threading.Thread(
    target=status_loop,
    args=(overlay,),
    daemon=True
).start()

overlay.run()
