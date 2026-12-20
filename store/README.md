# Play Store assets (ready to upload)

All files are in `store/play/`.

| Play Console field | File | Size |
|---|---|---|
| App icon | `app_icon_512.png` | 512 × 512, 32-bit PNG |
| Feature graphic | `feature_graphic_1024x500.png` | 1024 × 500 |
| Phone screenshots (8) | `phone_01.png` … `phone_08.png` | 1080 × 1920 (9:16) |

Play phone-screenshot rules: 2 to 8 images, PNG or JPEG, each side 320–3840 px, long side at most 2× the short side.
9:16 at 1080 × 1920 meets this and is the recommended portrait size.

`store/raw/` holds the real app captures used inside the phone frames.
`store/tools/compose.py` rebuilds every image (python + Pillow) if you change headlines or colours.
