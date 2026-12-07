<!-- the_local:begin -->
## Delegate to your locals

This project has installed expert subagents. Before doing work yourself,
check whether a local owns it and delegate — never work from memory on
something a local covers:

- UI — pages, forms, tables, navigation, dashboards → keystone_ui-* agents
- versions of a record — numbered copies of a record's contents kept per account unless the record type opts out of accounts, drafts kept apart from the live version, publishing a version through a write-back the host supplies that is handed only what differs, refusing stale drafts and versions that point at deleted records, reading older document shapes in the current shape, and loading an earlier full copy back as a draft → lineage-* agents
- resident Claude Code experts — authoring a gem's locals and installing them into a host → the_local-* agents

See each agent's description for specifics.
<!-- the_local:end -->
