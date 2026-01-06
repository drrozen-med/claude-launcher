# Contributing to Claude Launcher

Contributions are welcome! Here's how you can help:

## Ways to Contribute

1. **Add new providers** - Together AI, OpenRouter, DeepSeek, etc.
2. **Improve documentation** - Fix typos, add examples, clarify instructions
3. **Bug fixes** - Report and fix issues
4. **Feature requests** - Suggest new features or improvements

## Development Setup

```bash
# Fork and clone the repo
git clone https://github.com/YOUR_USERNAME/claude-launcher.git
cd claude-launcher

# Create a feature branch
git checkout -b feature/your-feature-name

# Make your changes
# Test locally
./cc-launch.sh --provider zai --model glm-4.6

# Commit and push
git add .
git commit -m "feat: add your feature"
git push origin feature/your-feature-name
```

## Code Style

- Follow bash best practices (ShellCheck compliance)
- Add comments for complex logic
- Update documentation for new features

## License

MIT License - Feel free to fork and modify!
