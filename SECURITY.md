# Security policy

## Reporting a vulnerability

Use GitHub's private vulnerability reporting: [Security → Report a vulnerability](https://github.com/ThorFuchs/Swift-Liquid-Hummingbird/security/advisories/new). Do not put exploit details, credentials or real customer data in public issues. Include the package versions from your `Package.resolved`, your platform and `swift --version`, and a minimal reproducer.

Reports get best-effort review; there is no guaranteed response time.

If the problem is in Liquid parsing or rendering rather than in this adapter, report it to [Swift-Liquid](https://github.com/ThorFuchs/Swift-Liquid/security) instead.

## Supported versions

Only the latest release on `main` (Hummingbird 2) gets fixes.

## Scope

Liquid does not escape output automatically. Every value that is not trusted HTML needs `| escape` in the template; the adapter does not add it. Templates should come from the application, not from users. Swift-Liquid's limits (source size, output size, loop iterations, render steps, depth) bound each render; they are logical limits, not CPU-time or memory guarantees. Request data reaches a template only through the context your route builds. Errors are answered with a 500 whose body does not contain the error text.
