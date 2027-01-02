"""Cross-check native and legacy Steam discovery without touching user data."""
import os
import re
from pathlib import Path
import sys
import tempfile
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import game_art

with tempfile.TemporaryDirectory() as tmp, patch.dict(os.environ, HOME=tmp):
    home = Path(tmp)
    data = home / "data"
    apps = data / "applications"
    apps.mkdir(parents=True)
    (apps / "sample.desktop").write_bytes(b"Icon=steam_icon_77\r\nIcon=steam_icon_0\n")
    for root in (data, home / ".var/app/com.valvesoftware.Steam/data"):
        icons = root / "icons/hicolor/128x128/apps"
        icons.mkdir(parents=True)
        for key in ["42", "01", "xyz", "77"]:
            (icons / f"steam_icon_{key}.png").touch()
    expected = {"steam_icon_42", "steam_icon_77"}
    assert game_art.native("steam", data, home) == b"steam_icon_42\nsteam_icon_77\n"
    assert game_art.steam_names(data) == expected
    with patch.object(game_art, "BINARY", home / "missing"):
        assert expected == {n for n in game_art.steam_names(data)
                            if re.fullmatch(r"steam_icon_[1-9][0-9]*", n)}
    sample = Path(__file__).resolve().parents[1] / "docs/Orbit.jpg"
    with patch.object(game_art.shutil, "which", return_value=None):
        output = game_art.render(str(sample), data)
        assert output[:8] == b"\x89PNG\r\n\x1a\n"
        assert output[16:24] == (256).to_bytes(4, "big") * 2
        raw = sample.read_bytes()
        frame = len(raw).to_bytes(4, "big") + raw
        bad = (3).to_bytes(4, "big") + b"bad"
        reply = game_art.native("batch", raw=frame + bad + frame + bytes(4))
        expected_frame = len(output).to_bytes(4, "big") + output
        assert reply == expected_frame + bytes(4) + expected_frame
        assert game_art.native("batch", raw=frame[:-1]) is None
print("Native icon integration passed")
