//! Read-only helpers. The installer remains responsible for backups and atomic writes.
use image::{
    imageops::{self, FilterType},
    ImageFormat, ImageReader, Limits, Rgba, RgbaImage,
};
use std::{
    collections::BTreeSet,
    env,
    error::Error,
    fs,
    io::{self, Cursor, Read, Write},
    path::{Path, PathBuf},
};

type Result<T> = std::result::Result<T, Box<dyn Error>>;
const MAX_BYTES: u64 = 16 * 1024 * 1024;

fn steam_id(name: &str) -> bool {
    name.strip_prefix("steam_icon_").is_some_and(|id| {
        !id.is_empty() && !id.starts_with('0') && id.bytes().all(|b| b.is_ascii_digit())
    })
}

fn entries(dir: &Path) -> impl Iterator<Item = PathBuf> {
    fs::read_dir(dir)
        .into_iter()
        .flatten()
        .flatten()
        .map(|e| e.path())
}

fn discover(data: &Path, home: &Path) -> BTreeSet<String> {
    let mut names = BTreeSet::new();
    for root in [
        data.join("icons/hicolor"),
        home.join(".var/app/com.valvesoftware.Steam/data/icons/hicolor"),
    ] {
        for size in entries(&root) {
            for file in entries(&size.join("apps")) {
                if let Some(name) = file
                    .file_name()
                    .and_then(|s| s.to_str())
                    .and_then(|s| s.strip_suffix(".png"))
                    .filter(|s| steam_id(s))
                {
                    names.insert(name.to_owned());
                }
            }
        }
    }
    for path in entries(&data.join("applications")) {
        if path.extension().is_none_or(|x| x != "desktop") || !path.is_file() {
            continue;
        }
        if let Ok(bytes) = fs::read(path) {
            for name in String::from_utf8_lossy(&bytes)
                .lines()
                .filter_map(|s| s.strip_prefix("Icon="))
                .map(str::trim_end)
                .filter(|s| steam_id(s))
            {
                names.insert(name.to_owned());
            }
        }
    }
    names
}

fn render(raw: &[u8]) -> Result<Vec<u8>> {
    if raw.len() as u64 > MAX_BYTES {
        return Err("image too large".into());
    }
    let format = image::guess_format(raw)?;
    if !matches!(
        format,
        ImageFormat::Png | ImageFormat::Jpeg | ImageFormat::Ico
    ) {
        return Err("unsupported image".into());
    }
    let mut reader = ImageReader::with_format(Cursor::new(raw), format);
    let mut limits = Limits::default();
    limits.max_image_width = Some(4096);
    limits.max_image_height = Some(4096);
    limits.max_alloc = Some(96 * 1024 * 1024);
    reader.limits(limits);
    let mut art = reader
        .decode()?
        .resize(168, 168, FilterType::Triangle)
        .into_rgba8();
    for px in art.pixels_mut() {
        let [r, g, b, a] = px.0;
        let y = ((54 * r as u32 + 183 * g as u32 + 19 * b as u32 + 128) >> 8) as u8;
        *px = Rgba([y, y, y, a]);
    }
    // Antialiased graphite disc and light rim, matching the legacy compositor.
    let mut canvas = RgbaImage::from_fn(256, 256, |x, y| {
        let dx = x as f32 - 127.5;
        let dy = y as f32 - 127.5;
        let radius = (dx * dx + dy * dy).sqrt();
        let base = (123.5 - radius).clamp(0., 1.) * 0.52;
        let rim = (2. - (radius - 123.).abs()).clamp(0., 1.) * 0.10;
        let alpha = rim + base * (1. - rim);
        if alpha == 0. {
            return Rgba([0; 4]);
        }
        let v = (10. + 245. * rim / alpha).round() as u8;
        Rgba([v, v, v, (255. * alpha).round() as u8])
    });
    imageops::overlay(
        &mut canvas,
        &art,
        ((256 - art.width()) / 2).into(),
        ((256 - art.height()) / 2).into(),
    );
    let mut png = Cursor::new(Vec::new());
    canvas.write_to(&mut png, ImageFormat::Png)?;
    Ok(png.into_inner())
}

fn main() -> Result<()> {
    let mut args = env::args_os().skip(1);
    match args.next().as_deref().and_then(|s| s.to_str()) {
        Some("batch") => {
            // Each request and reply is length-prefixed. Zero means no image.
            let mut input = io::stdin().lock();
            let mut output = io::stdout().lock();
            loop {
                let mut header = [0; 4];
                input.read_exact(&mut header)?;
                let len = u32::from_be_bytes(header);
                if len == 0 {
                    break;
                }
                if u64::from(len) > MAX_BYTES {
                    return Err("oversized batch input".into());
                }
                let mut raw = vec![0; len as usize];
                input.read_exact(&mut raw)?;
                let png = render(&raw).unwrap_or_default();
                output.write_all(&u32::try_from(png.len())?.to_be_bytes())?;
                output.write_all(&png)?;
            }
            output.flush()?;
        }
        Some("render") => {
            let mut raw = Vec::new();
            io::stdin().take(MAX_BYTES + 1).read_to_end(&mut raw)?;
            io::stdout().write_all(&render(&raw)?)?;
        }
        Some("steam") => {
            let data = args.next().ok_or("missing data directory")?;
            let home = args.next().ok_or("missing home")?;
            for name in discover(Path::new(&data), Path::new(&home)) {
                println!("{name}")
            }
        }
        _ => return Err("expected batch, render or steam DATA HOME".into()),
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn valid_ids() {
        assert!(steam_id("steam_icon_73"));
        for bad in [
            "steam_icon_",
            "steam_icon_0",
            "steam_icon_01",
            "steam_icon_../foo",
            "steam_icon_3.png",
        ] {
            assert!(!steam_id(bad))
        }
    }
    #[test]
    fn malformed() {
        assert!(render(b"not an image").is_err());
        assert!(render(b"\x89PNG\r\n\x1a\n").is_err());
    }
    #[test]
    fn centered_gray() {
        let mut input = Cursor::new(Vec::new());
        RgbaImage::from_pixel(32, 16, Rgba([255, 0, 0, 255]))
            .write_to(&mut input, ImageFormat::Png)
            .unwrap();
        let output = image::load_from_memory(&render(input.get_ref()).unwrap())
            .unwrap()
            .into_rgba8();
        assert_eq!(output.dimensions(), (256, 256));
        assert_eq!(output[(0, 0)][3], 0);
        assert_eq!(output[(128, 128)].0, [54, 54, 54, 255]);
        assert_eq!(output[(128, 70)][3], 133);
    }
}
