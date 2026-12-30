//! Update feed of the Orbit client: `orbit-update.json`, published by
//! `.github/workflows/orbit-windows.yml` next to the installer.

use crate::{
    common::SOFTWARE_UPDATE_URL, hbbs_http::create_http_client_with_url_strict,
    update_metadata::VerifiedUpdateArtifact,
};
use hbb_common::{bail, log, ResultType};
use serde_derive::Deserialize;
use std::{io::Read, path::PathBuf, time::Duration};

const RELEASES_URL: &str = "https://github.com/OrbitAutomacao/rustdesk/releases";
const FEED_FILE: &str = "orbit-update.json";
const INSTALLER_FILE: &str = "Orbit-Suporte-Remoto-Windows-x64.exe";
const FEED_MAX_BYTES: u64 = 64 * 1024;
const FEED_TIMEOUT: Duration = Duration::from_secs(30);

#[derive(Deserialize)]
struct Feed {
    build: u64,
    version: String,
    size: u64,
    sha256: String,
}

impl Feed {
    fn parse(bytes: &[u8]) -> ResultType<Self> {
        let feed: Self = serde_json::from_slice(bytes)?;
        let is_version = feed.version.split('.').count() == 3
            && feed
                .version
                .split('.')
                .all(|part| !part.is_empty() && part.bytes().all(|b| b.is_ascii_digit()));
        let is_sha256 = feed.sha256.len() == 64
            && feed
                .sha256
                .bytes()
                .all(|b| matches!(b, b'0'..=b'9' | b'a'..=b'f'));
        if feed.build == 0 || feed.size == 0 || !is_version || !is_sha256 {
            bail!("Invalid Orbit update feed");
        }
        Ok(feed)
    }

    fn tag(&self) -> String {
        format!("orbit-v{}-{}", self.version, self.build)
    }

    fn page_url(&self) -> String {
        format!("{RELEASES_URL}/tag/{}", self.tag())
    }

    fn installer_url(&self) -> String {
        format!("{RELEASES_URL}/download/{}/{INSTALLER_FILE}", self.tag())
    }
}

/// Number of the GitHub Actions run that built this executable, 0 for a local build.
fn current_build() -> u64 {
    option_env!("ORBIT_BUILD")
        .and_then(|build| build.parse().ok())
        .unwrap_or(0)
}

fn fetch_feed() -> ResultType<Feed> {
    let url = format!("{RELEASES_URL}/latest/download/{FEED_FILE}");
    let response = create_http_client_with_url_strict(&url)?
        .get(&url)
        .timeout(FEED_TIMEOUT)
        .send()?;
    if !response.status().is_success() {
        bail!("Orbit update feed answered {}", response.status());
    }
    let mut bytes = Vec::new();
    response.take(FEED_MAX_BYTES).read_to_end(&mut bytes)?;
    Feed::parse(&bytes)
}

pub fn check() -> ResultType<()> {
    SOFTWARE_UPDATE_URL.lock().unwrap().clear();
    let current = current_build();
    if current == 0 {
        return Ok(());
    }
    let feed = fetch_feed()?;
    if feed.build <= current {
        return Ok(());
    }
    let page_url = feed.page_url();
    log::info!("Orbit update available: {}", feed.tag());
    let event = serde_json::json!({
        "name": "check_software_update_finish",
        "url": page_url,
    });
    let _ = crate::flutter::push_global_event(crate::flutter::APP_TYPE_MAIN, event.to_string());
    *SOFTWARE_UPDATE_URL.lock().unwrap() = page_url;
    Ok(())
}

pub fn artifact(page_url: &str) -> ResultType<VerifiedUpdateArtifact> {
    let feed = fetch_feed()?;
    if feed.build <= current_build() || feed.page_url() != page_url {
        bail!("The Orbit release changed, check for updates again");
    }
    Ok(VerifiedUpdateArtifact {
        url: feed.installer_url(),
        version: feed.version,
        size: feed.size,
        sha256: feed.sha256,
    })
}

pub fn download_file(url: &str) -> Option<PathBuf> {
    let tag = url
        .strip_prefix(RELEASES_URL)?
        .strip_prefix("/download/")?
        .strip_suffix(INSTALLER_FILE)?
        .strip_suffix('/')?;
    let is_tag = tag.starts_with("orbit-v")
        && tag
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || matches!(b, b'.' | b'-'));
    is_tag.then(|| std::env::temp_dir().join(format!("{tag}-{INSTALLER_FILE}")))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn feed_points_to_the_installer_of_its_own_release() {
        let json = format!(
            r#"{{"build":8,"version":"1.5.4","size":10,"sha256":"{}"}}"#,
            "a".repeat(64)
        );
        let feed = Feed::parse(json.as_bytes()).expect("valid feed");
        assert_eq!(
            feed.page_url(),
            "https://github.com/OrbitAutomacao/rustdesk/releases/tag/orbit-v1.5.4-8"
        );
        assert!(download_file(&feed.installer_url()).is_some());
    }

    #[test]
    fn feed_with_a_version_that_changes_the_url_is_rejected() {
        let json = format!(
            r#"{{"build":8,"version":"1.5.4/../x","size":10,"sha256":"{}"}}"#,
            "a".repeat(64)
        );
        assert!(Feed::parse(json.as_bytes()).is_err());
        assert!(download_file("https://github.com/other/rustdesk/releases/download/orbit-v1.5.4-8/Orbit-Suporte-Remoto-Windows-x64.exe").is_none());
    }
}
