# Security

Diskey reads the file system and moves files, so two kinds of problem are treated as security issues:

- **Data safety:** Diskey selects, moves, or deletes something it should not, follows a link out of its intended location, restores over an existing file, or can be tricked into acting on a file that was swapped after the scan.
- **Classic security:** anything that lets another program or a crafted file make Diskey act outside what the user approved, or exposes data Diskey stores.

## Reporting

Please do not open a public issue for these. Report privately through GitHub: open the repository's **Security** tab and choose **Report a vulnerability**.

Include what you can of:

- the Diskey commit you built;
- your macOS version and Mac type;
- the steps, ideally with a disposable test folder or test app, not real data;
- what Diskey did and what you expected.

We are a small volunteer team. We aim to reply within a week and will credit you in the fix unless you prefer otherwise.

## Supported versions

Only the latest commit on `main` is supported. There are no released versions yet.

## If Diskey removed something you need

Open **Recovery** in the Cleanup or Applications screen and restore it, or check the macOS Trash. Items are not permanently deleted unless you did so from the Trash screen or emptied the Trash yourself.
