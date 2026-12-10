---
name: Release template
about: Create or coordinate a DDS-RTPS release
title: 'Release: v<major>.<minor>.<year>'
labels: ''
assignees: ''

---

Creating release `<release-tag>`.

## Release dates

| Milestone / detail | Date or information |
| --- | --- |
| Feature freeze (30 days before DDS-PSIG) | `<YYYY-MM-DD>` |
| Binary freeze (10 days before DDS-PSIG) | `<YYYY-MM-DD>` |
| DDS-PSIG meeting / planned publication | `<YYYY-MM-DD>` |
| Test-results review location | `<URL>` |
| DDS-PSIG approval for an additional release | `<status>` |

## New or replacement executable uploads

Copy the information from the release notes specifying which executable was used
for this release. Keeping this as a placeholder:

### `<executable filename including product and version>`

- Date: `<dd-mm-yyyy>`
- Build branch: `<branch name>`
- Build commit: `<full Git commit hash>`
- Executable SHA-256 (not the ZIP): `<64 hexadecimal digits>`
- Build files: [Building configuration (Makefile, CMake, etc...) at the recorded commit](URL_AT_BUILD_COMMIT)

Build commands and options:
```sh
<commands used to build this executable from the recorded commit>
```

## Release checklist

- [ ] Use the same release title and tag: `v<major>.<minor>.<year>`.
- [ ] After DDS-PSIG approves publication, run workflow 4 to create the
      `-final` source tag. Do not create a second GitHub Release.
