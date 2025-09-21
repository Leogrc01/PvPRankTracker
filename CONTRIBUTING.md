# Contributing to PvP Rank Tracker

First off, thank you for considering contributing to PvP Rank Tracker! 🎉

The following guidelines will help you contribute effectively to this project.

## 🤝 Code of Conduct

### Our Pledge
We are committed to making participation in this project a harassment-free experience for everyone, regardless of age, body size, disability, ethnicity, gender identity and expression, level of experience, nationality, personal appearance, race, religion, or sexual identity and orientation.

### Our Standards
- Use welcoming and inclusive language
- Be respectful of differing viewpoints and experiences
- Gracefully accept constructive criticism
- Focus on what is best for the community
- Show empathy towards other community members

## 🚀 How to Contribute

### Reporting Bugs 🐛

Before creating bug reports, please check the existing issues to avoid duplicates.

**When submitting a bug report, please include:**
- **Clear title** describing the issue
- **WoW version** you're using
- **Addon version** you're using
- **Steps to reproduce** the behavior
- **Expected behavior** vs **actual behavior**
- **Screenshots** if applicable
- **Error messages** from `/console scriptErrors 1`
- **Other addons** you're using (potential conflicts)

**Bug Report Template:**
```markdown
**Addon Version:** 1.0.0
**WoW Version:** 11.2.0 (The War Within)
**Other Addons:** ElvUI, WeakAuras, etc.

**Bug Description:**
Brief description of the bug

**Steps to Reproduce:**
1. Go to '...'
2. Click on '...'  
3. See error

**Expected Behavior:**
What should happen

**Screenshots:**
If applicable, add screenshots

**Error Messages:**
Any Lua errors from the game
```

### Suggesting Features 💡

Feature requests are welcome! Please:
- Check existing feature requests first
- Explain the problem your feature would solve
- Describe your proposed solution
- Consider alternative solutions
- Explain why this feature would benefit other users

**Feature Request Template:**
```markdown
**Problem Statement:**
What problem does this solve?

**Proposed Solution:**
Detailed description of your proposed feature

**Alternative Solutions:**
Any alternative approaches you considered

**Additional Context:**
Screenshots, mockups, or examples
```

### Pull Requests 🔧

1. **Fork** the repository
2. **Create** a feature branch from `main`:
   ```bash
   git checkout -b feature/your-feature-name
   ```
3. **Make** your changes following our coding standards
4. **Test** your changes thoroughly
5. **Commit** with clear, descriptive messages
6. **Push** to your fork
7. **Create** a Pull Request

**PR Requirements:**
- [ ] Code follows project style guidelines
- [ ] Self-review of code completed
- [ ] Code is commented, particularly in hard-to-understand areas
- [ ] Changes have been tested in-game
- [ ] Any dependent changes have been merged
- [ ] Changelog updated if needed

## 🏗️ Development Setup

### Prerequisites
- World of Warcraft (retail)
- Text editor or IDE (VS Code recommended)
- Git
- Basic knowledge of Lua and WoW API

### Local Development
1. **Clone** your fork:
   ```bash
   git clone https://github.com/yourusername/PvPRankTracker.git
   ```

2. **Symlink** to WoW addons directory:
   ```bash
   # Windows
   mklink /D "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns\PvPRankTracker" "C:\path\to\your\clone"
   
   # macOS/Linux  
   ln -s /path/to/your/clone "/Applications/World of Warcraft/_retail_/Interface/AddOns/PvPRankTracker"
   ```

3. **Enable** in-game and test your changes

### Testing
- Test basic functionality (`/pvprank` commands)
- Test in different PvP scenarios (BGs, Arenas, World PvP)
- Test with common addon combinations (ElvUI, WeakAuras)
- Check for Lua errors with `/console scriptErrors 1`

## 📝 Coding Standards

### Lua Style Guide
- **Indentation**: 4 spaces (no tabs)
- **Line length**: Maximum 100 characters  
- **Variables**: camelCase for local, PascalCase for global
- **Functions**: PascalCase for addon methods, camelCase for local functions
- **Comments**: Use `--` for single line, `--[[ ]]` for multi-line

**Example:**
```lua
-- Good
local function calculateRating(wins, losses)
    local totalGames = wins + losses
    return totalGames > 0 and (wins / totalGames) * 2000 or 0
end

function PvPRankTracker:UpdatePlayerRating(playerGUID, rating)
    -- Validate input parameters
    if not playerGUID or not rating then
        self:Debug("Invalid parameters for UpdatePlayerRating")
        return false
    end
    
    -- Update the rating cache
    self.playerRatings[playerGUID] = {
        rating = rating,
        timestamp = GetTime()
    }
    
    return true
end
```

### File Organization
- **One feature per file** when possible
- **Descriptive file names** (e.g., `NameplateHandler.lua`)
- **Consistent module structure**:
  ```lua
  -- File header comment
  local addonName, addon = ...
  
  -- Local variables and constants
  local SOME_CONSTANT = 100
  
  -- Local functions
  local function helperFunction()
      -- implementation
  end
  
  -- Public addon methods
  function PvPRankTracker:PublicMethod()
      -- implementation
  end
  ```

### WoW API Best Practices
- **Register events** properly and clean up on disable
- **Use secure functions** when dealing with protected functionality
- **Cache API calls** when appropriate
- **Handle edge cases** gracefully
- **Provide fallbacks** for missing data

### Error Handling
```lua
-- Good error handling
local function safeApiCall()
    local success, result = pcall(SomeWoWAPIFunction)
    if not success then
        PvPRankTracker:Debug("API call failed: " .. tostring(result))
        return nil
    end
    return result
end
```

## 🏷️ Commit Message Guidelines

Use clear, descriptive commit messages:

**Format:**
```
type(scope): description

[optional body]

[optional footer]
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or changing tests
- `chore`: Maintenance tasks

**Examples:**
```
feat(community): add trust system for shared ratings

fix(nameplate): resolve icon positioning with ElvUI

docs(readme): update installation instructions

refactor(core): simplify event handler registration
```

## 🧪 Testing Guidelines

### Manual Testing Checklist
- [ ] Addon loads without errors
- [ ] Personal rating frame displays correctly
- [ ] Nameplate icons appear on enemy players
- [ ] Community database sharing works in guild
- [ ] Slash commands respond properly
- [ ] Settings persist across login/logout
- [ ] Performance is acceptable in large battles

### Common Test Scenarios
1. **Fresh install** - Test first-time user experience
2. **Guild interaction** - Share ratings with guild members
3. **PvP combat** - Test in BGs, Arenas, World PvP
4. **Addon conflicts** - Test with popular addon combinations
5. **Edge cases** - Very high/low ratings, network issues

## 📚 Resources

### WoW API Documentation
- [WoW API Documentation](https://wowpedia.fandom.com/wiki/World_of_Warcraft_API)
- [Interface/AddOn Kit](https://www.townlong-yak.com/framexml/live)
- [Lua 5.1 Reference](https://www.lua.org/manual/5.1/)

### Community Resources  
- [WoW Interface](https://www.wowinterface.com/)
- [CurseForge](https://www.curseforge.com/wow/addons)
- [WoW Addons Discord](https://discord.gg/wowaddons)

## 🎖️ Recognition

Contributors will be recognized in:
- GitHub contributors list
- Addon credits (in-game)
- Release notes for significant contributions

## 📞 Questions?

If you have questions about contributing:
- Open a [GitHub Discussion](https://github.com/0kleoo/PvPRankTracker/discussions)
- Check the [Wiki](https://github.com/0kleoo/PvPRankTracker/wiki)
- Ask in project Discord (if available)

## 📄 License

By contributing, you agree that your contributions will be licensed under the same license as the project.

---

**Thank you for helping make PvP Rank Tracker better for everyone!** 🚀