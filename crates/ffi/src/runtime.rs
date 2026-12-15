//! One tokio runtime for the whole app: the engine spawns its live streams, alerts and
//! module watchers on it, and every bridge call that awaits the engine blocks on it from
//! flutter_rust_bridge's worker pool (never the Flutter UI thread).

use std::sync::OnceLock;

use tokio::runtime::Runtime;

pub(crate) fn runtime() -> &'static Runtime {
    static RUNTIME: OnceLock<Runtime> = OnceLock::new();
    RUNTIME.get_or_init(|| {
        tokio::runtime::Builder::new_multi_thread()
            .worker_threads(2)
            .thread_name("sandchart-engine")
            .enable_all()
            .build()
            .expect("cannot start the engine runtime")
    })
}
