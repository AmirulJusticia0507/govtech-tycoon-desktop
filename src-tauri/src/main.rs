#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::{fs, path::PathBuf};
use tauri::{AppHandle, Manager};

fn save_path(app: &AppHandle) -> Result<PathBuf, String> {
    let dir = app.path().app_data_dir().map_err(|error| error.to_string())?;
    fs::create_dir_all(&dir).map_err(|error| error.to_string())?;
    Ok(dir.join("save-game.json"))
}

#[tauri::command]
fn save_game(app: AppHandle, payload: String) -> Result<(), String> {
    serde_json::from_str::<serde_json::Value>(&payload).map_err(|error| error.to_string())?;
    fs::write(save_path(&app)?, payload).map_err(|error| error.to_string())
}

#[tauri::command]
fn load_game(app: AppHandle) -> Result<String, String> {
    fs::read_to_string(save_path(&app)?).map_err(|error| error.to_string())
}

fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![save_game, load_game])
        .run(tauri::generate_context!())
        .expect("failed to run GovTech Tycoon desktop shell");
}
