# Contributing

1. After extracting a source archive, run `chmod +x build.sh test.sh`. Run `./test.sh` on Apple Silicon macOS before making changes.
2. Keep changes small, explain the reason, and include synthetic tests for changes to date/status logic.
3. For UI changes, rebuild and check keyboard navigation, accessibility labels, minimum window layout, date navigation and persistence in an isolated test account or synthetic environment.
4. Keep the app offline, avoid unnecessary dependencies, and do not request new OS permissions without a documented user benefit.
5. No real prayer history, account details or other private information should be included in a bug report or fixture.
6. Be respectful: the journal records user-selected statuses and makes no religious judgments.

Ideas for future improvements (not implemented): optional dark appearance, isolated UI automation tests, accessible export and reset controls, Intel compatibility, and additional language options.
