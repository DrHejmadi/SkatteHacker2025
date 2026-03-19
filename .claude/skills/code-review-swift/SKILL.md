---
name: code-review-swift
description: Review Swift/SwiftUI code quality for SkatteHacker 2025. Use when the user asks for code review, refactoring suggestions, or when checking code quality. Enforces Swift best practices, SwiftUI patterns, and financial calculation safety.
---

# Swift Code Review for SkatteHacker 2025

## SwiftUI Best Practices
- Extract complex views into separate structs
- Use `@ViewBuilder` for conditional content
- Prefer `.task {}` over `.onAppear` for async work
- Use environment values for shared state

## Financial Calculation Safety
- Use `Double` consistently (no Float)
- Always `max(0, ...)` before division to avoid negative/NaN
- Round final display values: `(value * 100).rounded() / 100`
- Never compare floating point with `==`, use tolerance
- Document tax rate sources in comments

## Swift Style
- 4-space indentation (Xcode default)
- Triple-slash `///` documentation on public APIs
- Group with `// MARK: -` sections
- Prefer `let` over `var`
- Use guard-let for early returns

## Common Issues in This Codebase
1. Long views (ContentView is 300+ lines) - extract subviews
2. Missing error handling in PDF parsing
3. Force-unwraps should be replaced with safe optionals
4. Hardcoded strings should use String Catalogs for i18n
5. Platform-specific code needs `#if os(iOS)` guards
