use rindexer::{indexer::ContractEventDependencies, manifest::yaml::read_manifest_raw};
use std::path::Path;

#[test]
fn delegation_streams_use_the_dependency_poller() {
    let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("rindexer.yaml");
    let manifest = read_manifest_raw(&path).expect("valid indexer manifest");
    let dependencies = ContractEventDependencies::parse(&manifest);

    for token in ["ARBToken", "UNIToken"] {
        for event in ["DelegateChanged", "DelegateVotesChanged"] {
            let status =
                ContractEventDependencies::dependencies_status(token, event, &dependencies);
            assert!(
                status.has_dependencies(),
                "{token}::{event} would use the live loop that can retain a stale retry ceiling"
            );
        }
    }
}
