<h2 align="center">
    <a href="https://httpie.io" target="blank_">
        <img height="100" alt="nullplatform" src="https://nullplatform.com/favicon/android-chrome-192x192.png" />
    </a>
    <br>
    <br>
    Nullplatform Build GitHub Action
    <br>
</h2>

## Overview

The "Nullplatform Build" GitHub Action allows you to query and interact with nullplatform application builds. It provides actions for creating new builds, updating existing builds, and managing associated assets. This action simplifies the process of working with Nullplatform build data within your workflows.

## Table of Contents

- [Overview](#overview)
- [Table of Contents](#table-of-contents)
- [Inputs](#inputs)
  - [`action`](#action)
  - [`id`](#id)
  - [`status`](#status)
  - [`application-id`](#application-id)
  - [`commit-id`](#commit-id)
  - [`commit-permalink`](#commit-permalink)
  - [`description`](#description)
  - [`branch`](#branch)
  - [`image-repository-url`](#image-repository-url)
  - [`github-token`](#github-token)
- [Outputs](#outputs)
  - [`id`](#id-1)
  - [`status`](#status-1)
  - [`application-id`](#application-id-1)
- [Usage](#usage)
  - [Use Case 1: Create a New Build](#use-case-1-create-a-new-build)
  - [Use Case 2: Update an Existing Build](#use-case-2-update-an-existing-build)
- [Releasing](#releasing)
- [License](#license)

## Inputs

### `action`

- **Description**: The build action controls what happens to the build. Can be one of: `create`, `update`.
- **Required**: Yes

### `id`

- **Description**: The build id.
- **Required**: No if creating a build, Yes if updating a build

### `status`

- **Description**: The build status. Can be one of: `pending`, `in_progress`, `failed`, `successful`.
- **Required**: No if creating a build, Yes if updating a build

### `application-id`

- **Description**: The application id to build.
- **Required**: Yes if creating a build, No if updating a build

### `commit-id`

- **Description**: The SHA commit. Defaults to current SHA commit
- **Required**: No

### `commit-permalink`

- **Description**: The commit web link.
- **Required**: No

### `description`

- **Description**: The build description. Defaults to the commit message — fetched via [`github-token`](#github-token) when the event payload does not include `head_commit` (e.g. `workflow_dispatch`), otherwise falls back to `Commit <sha>`.
- **Required**: No

### `branch`

- **Description**: The build branch. Defaults to the current workflow execution branch.
- **Required**: No

### `image-repository-url`

- **Description**: The image repository URL where the build asset was uploaded.
- **Required**: No

### `github-token`

- **Description**: GitHub token used to fetch commit metadata when it is not available in the event payload (for example on `workflow_dispatch`). Defaults to the automatically provided `${{ github.token }}`. The token needs the `contents: read` permission; if the workflow restricts permissions, add it explicitly.
- **Required**: No

## Outputs

### `id`

- **Description**: The build id.

### `status`

- **Description**: The new build status. Can be one of: `pending`, `in_progress`, `failed`, `successful`.

### `application-id`

- **Description**: The application id built.

## Usage

Here are some common use cases for this GitHub Action:

### Use Case 1: Create a New Build

```yaml
name: Create New Nullplatform Build
on:
  push:
    branches:
      - main

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Login to Nullplatform
      id: login
      uses: nullplatform/github-action-login@v1
      with:
        api-key: ${{ secrets.NULLPLATFORM_API_KEY }}

    - name: Create New Nullplatform Build
      id: create-build
      uses: nullplatform/github-action-build@v1
      with:
        action: create
        application-id: your-app-id

    - name: Use Build ID
      run: echo "New Build ID: ${{ steps.create-build.outputs.id }}"
```

In this example, the GitHub Action creates a new nullplatform build with a 'pending' status using the provided inputs.

### Use Case 2: Update an Existing Build

```yaml
name: Update Nullplatform Build Status
on:
  pull_request:
    types:
      - closed

jobs:
  update:
    runs-on: ubuntu-latest
    steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Login to Nullplatform
      id: login
      uses: nullplatform/github-action-login@v1
      with:
        api-key: ${{ secrets.NULLPLATFORM_API_KEY }}

    - name: Update Nullplatform Build Status
      id: update-build
      uses: nullplatform/github-action-build@v1
      with:
        action: update
        id: your-build-id
        status: successful

    - name: Use Updated Status
      run: echo "Updated Status: ${{ steps.update-build.outputs.status }}"
```

In this example, the GitHub Action updates an existing nullplatform build's status to 'successful' when a pull request is closed.

## Releasing

`main` only accepts changes through a pull request, so a release takes one script before the merge and one after it. Both run on an up-to-date `main` with a clean working tree, take a plain `x.y.z` version, and refuse one that is already published.

1. **Open the release PR**, with the dependencies installed (`npm ci`) and [`gh`](https://cli.github.com) logged in:

   ```bash
   ./update-version.sh <x.y.z>     # e.g. ./update-version.sh 1.3.0
   ```

   Creates a `release/v<x.y.z>` branch, bumps `package.json` and `package-lock.json`, regenerates `dist/`, and opens a PR titled `Version v<x.y.z>`. If it stops halfway, it prints how to start over.

2. **Squash and merge the PR**, then sync `main` and publish the tags:

   ```bash
   git checkout main && git pull
   ./tag-release.sh <x.y.z>        # e.g. ./tag-release.sh 1.3.0
   ```

   Creates the fixed `v<x.y.z>` tag and moves the major tag (`v1`, `v2`, ...), the one workflows pin, to the commit that set the version on `main`. Anything that came to `main` after that commit is listed and waits for the next release, so a release PR merged by rebase would lose its later commits. Both tags are pushed together or not at all, so if the push fails, run it again.

3. **Optional**: publish a GitHub Release for the changelog:

   ```bash
   gh release create v<x.y.z> --verify-tag --title "v<x.y.z>" --notes "..."
   ```

## License

This GitHub Action is licensed under the [MIT License](LICENSE).
