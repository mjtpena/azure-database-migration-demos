# Contributing to Azure Database Migration Demos

Thank you for your interest in contributing! This document provides guidelines for contributing to this project.

## 🎯 Ways to Contribute

- **Bug Reports** - Found something broken? Open an issue!
- **Feature Requests** - Have an idea? We'd love to hear it!
- **Documentation** - Help improve our docs
- **Code** - Fix bugs or add new features

## 🚀 Getting Started

1. **Fork** the repository
2. **Clone** your fork locally
3. **Create a branch** for your changes
4. **Make your changes**
5. **Test** your changes
6. **Submit a Pull Request**

## 📝 Development Guidelines

### PowerShell Scripts

- Use `Write-Host` with `-ForegroundColor` for user feedback
- Include proper error handling with `$LASTEXITCODE` checks
- Add script header comments explaining purpose
- Follow the naming convention: `XX-action-name.ps1`

```powershell
# =============================================================================
# Script: XX-script-name.ps1
# Purpose: Brief description of what the script does
# =============================================================================
```

### Terraform Files

- Use meaningful resource names
- Add descriptions to all variables
- Mark sensitive variables with `sensitive = true`
- Include `tags` on all resources
- Follow Azure naming conventions

### Documentation

- Update README.md for any new features
- Include code examples where helpful
- Keep language clear and concise

## ✅ Pull Request Checklist

Before submitting a PR, ensure:

- [ ] Scripts run without errors
- [ ] Terraform plans successfully
- [ ] No sensitive data (passwords, keys) is committed
- [ ] Documentation is updated if needed
- [ ] Code follows existing style conventions

## 🧪 Testing

Before submitting, test your changes:

```powershell
# Start local databases
docker compose up -d

# Run through the demo scripts
.\01-init-local-db.ps1
.\02-deploy-azure.ps1
# ... etc

# Cleanup
.\99-cleanup.ps1
docker compose down -v
```

## 📋 Issue Guidelines

When creating an issue, please include:

- **Clear title** describing the problem/request
- **Steps to reproduce** (for bugs)
- **Expected behavior**
- **Actual behavior**
- **Environment details** (OS, PowerShell version, etc.)

## 🔒 Security

- **Never** commit real passwords or API keys
- Use environment variables or `.tfvars` files (gitignored)
- Report security vulnerabilities privately

## 💬 Code of Conduct

- Be respectful and inclusive
- Welcome newcomers
- Focus on constructive feedback
- Keep discussions on-topic

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

## 🙏 Thank You!

Every contribution helps make this project better. We appreciate your time and effort!
