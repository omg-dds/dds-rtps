# Publishing an RTPS Interoperability Release

The default schedule is **one release per year, in March**. DDS-PSIG decides
at the March meeting whether to publish the current report or not. Opening the
GitHub Release for uploads does not commit the group to publication. Additional
releases require DDS-PSIG approval. For every release, there will be a GitHub
issue announcing the deadlines.

Each release has **two tags and one GitHub Release**. The first tag opens
binary collection; the second identifies the source used for the finished
interoperability report. Do not move either tag.

## Release timeline

```mermaid
flowchart LR
    open["Open release in GitHub"]
    coverage["30 days before DDS-PSIG<br/>New features support closes"]
    freeze["10 days before DDS-PSIG<br/>Report inputs freeze"]
    publish["Tag final source<br/>and publish report (run workflows 2, 3 and 4)"]
    open -->|Test results| coverage
    coverage -->|Fixes only| freeze
    freeze -->|DDS-PSIG approves publication| publish
```

| When | What happens |
| --- | --- |
| When the next cycle opens | Create the base tag and open its GitHub Release for binary uploads. Announce both deadlines via GitHub issue. |
| **30 calendar days before the publication date** | **Feature freeze.** If your executable adds support for a test, upload it by this date so other vendors have time to review the results. After this date and until the 10-day binary freeze, you may only fix tests your executable already supported. Share the rerun results; the fix must not break a previously passing test for any vendor pairing. |
| **10 calendar days before the publication date** | **Freeze all report inputs.** No new or replacement binaries, even for fixes. Review the frozen results and document any limitations without changing what was tested. |
| Publication date (DDS-PSIG meeting) | Decide whether to publish. Without DDS-PSIG approval, do not publish the report or create the final tag. |
| After publication is approved | Use workflows 2, 3, and 4 to publish the reviewed report. Workflow 4 creates the `-final` source tag; no second GitHub Release is needed. |

Specific dates information shall be provided in the release notes of the GitHub Release.

### What freezes at each deadline?

* **Feature freeze (normally 30 calendar days before DDS-PSIG):** Vendors
  must upload executables for newly supported tests by this deadline so others
  have time to review the results. Afterward, only fixes to already-supported
  tests are eligible. Vendors must share rerun results, and the fix must not
  introduce a regression. A regression occurs when a fix causes a previously
  passing test to fail for any vendor pairing.
* **Final freeze, or binary freeze (normally 10 calendar days before DDS-PSIG):**
  No new or replacement executables are accepted, even for fixes. Review the
  frozen binaries and results as they are; document limitations without
  changing what was tested.

Submissions received after the applicable deadline are outside the scope of
the current release. They can be considered in a later cycle.

> **Deadline meetings:** For every deadline, hold a short meeting with
> participating vendors. At the feature freeze, confirm which newly
> supported tests are in scope. At the binary freeze, confirm which executables
> and results are frozen and note any limitations for the report. Neither
> meeting reopens submissions or replaces the DDS-PSIG publication decision.

## 1. Open the upload release

Tag the starting revision with the base version
and [open the GitHub Release](./README.md#create-a-new-release). In the
release notes, identify the vendor executables carried forward, announce both
deadlines, and link to the review location. Keep this release marked
as latest until its report is finished.

## 2. Decide whether an upload is in scope

Before the binary freeze, merge all pull requests needed for each final
executable into `master`, then build that executable from the resulting
`master` commit. A build from a pull request branch is not a final executable.

Classify a replacement by **what it enables**:

* **New coverage:** If your executable adds support for a test, upload it by
  the **feature freeze** (normally 30 days before the meeting). This applies
  even if the test already exists in the suite or the same binary also fixes a
  bug. Identify the newly supported tests and share their results for review.
* **Fix only:** If your executable corrects a failure or incorrect result in a
  test it already supported, without adding coverage, upload the corrected
  binary by the **binary freeze** (normally 10 days before the meeting). By
  that same deadline, rerun the test again. After the feature freeze,
  a fix is not eligible if it breaks a previously passing test for any vendor
  pairing. If a binary also adds coverage after the feature freeze, submit a
  fix-only build by the binary freeze or defer the change.

```mermaid
flowchart LR
    scope{"Does the binary add any newly supported test?"}
    scope -->|Yes| early{"Did the vendor upload the binary by the 30-day deadline?"}
    scope -->|No, fix only| late{"Did the vendor upload the corrected binary and rerun results by the 10-day deadline?"}
    early -->|Yes| eligible["Eligible for this release"]
    late -->|Yes| regression{"Does the fix break a previously passing test after the feature freeze?"}
    regression -->|No| eligible
    regression -->|Yes| excluded
    early -->|No| excluded["Not eligible for this release"]
    late -->|No| excluded
```

After the binary freeze, keep the binaries, test suite, and results unchanged.
If review uncovers a defect, document it as a limitation in the documentation rather
than substituting an unreviewed result.
If a test incorrectly reports a failure, the report can document the false
positive and its cause without changing the recorded result.

> **Note:** If several test failures indicate that a binary is out of date,
> the published report may omit it. Record the observed failures and the
> reason for the omission; the submission window stays closed.

**Example submissions** (days counted before DDS-PSIG):

| Submission | Decision |
| --- | --- |
| A vendor uploads a binary for a previously unsupported test 28 days before the meeting. | Not eligible for this release: the binary missed the 30-day deadline. |
| A binary fixes a timeout in an already supported test. The vendor shares the fix and rerun results 12 days before the meeting. | Eligible for this release: coverage is unchanged and the binary freeze has not started. |
| The fix arrives 15 days before the meeting but breaks three previously passing tests with the same or another vendor. | Not eligible: the fix introduces regressions after the 30-day feature freeze, even though it meets the 10-day submission deadline. |
| The same fix and results arrive 4 days before the publication date. | Keep the frozen binary, document the timeout in this report, and defer the fix. |

## 3. Record each binary upload in the release notes

For each new or replacement [binary upload](./README.md#upload-executable),
list the executable filename and the **full Git commit hash used to build it**
together in the GitHub Release notes. Link the test results to a build record
that includes:

* **Executable filename**, which already identifies the DDS product and version used.
* **Date** the executable was built, in `dd-mm-yyyy` format.
* **Source branch and exact commit** used to build it (`master` for the final executable).
* **SHA-256 checksum of the executable** that was tested, not of its ZIP archive.
* **Build instructions**: link to the build files at that commit on the build
  branch (for example, a Makefile or CMake configuration) and give the commands
  and options used to build the executable.

Copy this block into the GitHub Release notes once per executable and replace
the placeholders:

````markdown
### `<executable filename including product and version>`

- Date: dd-mm-yyyy
- Build branch: `<branch name>`
- Build commit: `<full Git commit hash>`
- Executable SHA-256 (not the ZIP): `<64 hexadecimal digits>`
- Build files: [Building configuration (Makefile, CMake, etc...) at the recorded commit](URL_AT_BUILD_COMMIT)

Build commands and options:
```sh
<commands used to build this executable from the recorded commit>
```
````

## 4. Release process: Finish the report and tag its source

1. Run the [interoperability workflow](./README.md#automation-with-github-actions)
   from the `master` branch using the frozen executables and the intended final source commit.
2. Review the generated report and build records for completeness and accuracy.
3. Generate the reviewed documentation with workflow 3. Run workflow 4 only
   after DDS-PSIG approves publication.
4. Workflow 4 reads the latest GitHub Release's tag, appends `-final`,
   and creates the resulting tag at the verified
   documentation commit before deploying to Pages.

**Tag example:** If the upload release is tagged `v2.2.2027`, publication
creates `v2.2.2027-final` without moving `v2.2.2027`.

To rebuild a reported executable, check out the **final tag** and use the
recorded vendor dependencies and build settings. The checksum identifies
the exact binary tested; claiming a byte-for-byte reproducible build requires
rebuilding it and matching that checksum.

## Release checklist

1. **Open the cycle:** Create the base tag and GitHub Release. Announce both
   deadlines for the March meeting or the schedule approved by DDS-PSIG.
2. **Record each binary upload:** List the executable, source commit, SHA-256,
   and build instructions in the release notes. Build final executables from
   `master` after all required PRs have merged.
3. **30 days before the meeting:** Close submissions for newly supported tests.
   Afterward, accept only fixes with rerun results and no regressions.
4. **10 days before the meeting:** Freeze all binaries and report inputs. Run
   the tests on the frozen inputs and review the report.
5. **At the DDS-PSIG meeting:** Publish only if DDS-PSIG approves. Workflow 4
   creates the `-final` tag and publishes the reviewed report; no second GitHub
   Release is needed.
