use serde::Deserialize;
use std::path::{Path, PathBuf};

/// Reads an external locale JSON file from the `locales` folder next to the
/// executable, so translations can be updated after the program is built
/// without rebuilding the application.
///
/// Returns the raw file contents as a String, or an error if the file is
/// missing or cannot be read.
#[tauri::command]
pub async fn read_locale_file(lang: String) -> Result<String, String> {
    let exe_dir = std::env::current_exe()
        .ok()
        .and_then(|p| p.parent().map(|p| p.to_path_buf()))
        .unwrap_or_else(|| std::env::current_dir().unwrap_or_default());

    let locales_dir: PathBuf = exe_dir.join("locales");
    let file_path: PathBuf = locales_dir.join(format!("{}.json", lang));

    if !file_path.is_file() {
        return Err(format!(
            "locale file not found: {}",
            file_path.display()
        ));
    }

    tokio::fs::read_to_string(&file_path)
        .await
        .map_err(|err| format!("failed to read {}: {}", file_path.display(), err))
}
