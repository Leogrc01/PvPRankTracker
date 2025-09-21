# GitHub Repository Setup Guide

This guide will help you set up your PvP Rank Tracker repository on GitHub.

## 🚀 Initial Repository Setup

### 1. Create Repository on GitHub

1. **Go to GitHub** and click "New repository"
2. **Repository settings**:
   ```
   Repository name: PvPRankTracker
   Description: WoW addon that displays PvP ranks on nameplates with community database
   Public repository (recommended for open source)
   Initialize with README: ✅ (check this)
   Add .gitignore: None (we have our own)
   Choose a license: None (we have our own)
   ```
3. **Click "Create repository"**

### 2. Clone and Setup Local Repository

```bash
# Clone your new repository
git clone https://github.com/0kleoo/PvPRankTracker.git
cd PvPRankTracker

# Remove the default README (we'll replace it)
rm README.md

# Copy all files from your local development
cp -r /path/to/PvPRankTracker-GitHub/* .

# Add all files
git add .

# Initial commit
git commit -m "feat: initial release of PvP Rank Tracker v1.0.0

- Add nameplate rank display system
- Add personal rating tracker with movable frame
- Add revolutionary community database for P2P rating sharing
- Add external API integration framework
- Add comprehensive documentation and setup guides"

# Push to GitHub
git push origin main
```

### 3. Configure Repository Settings

**Go to your repository settings and configure:**

#### General Settings
- **Default branch**: `main`
- **Features**:
  - ✅ Wikis (for documentation)
  - ✅ Issues (for bug reports)
  - ✅ Discussions (for community)
  - ✅ Projects (for roadmap)

#### Security & Analysis
- ✅ **Private vulnerability reporting**
- ✅ **Dependency graph**
- ✅ **Dependabot security updates**

#### Pages (Optional)
- Enable GitHub Pages for documentation
- Source: Deploy from branch `main` / `docs`

### 4. Set Up Branch Protection (Optional but Recommended)

1. **Go to Settings → Branches**
2. **Add rule** for `main` branch:
   - ✅ Require pull request reviews before merging
   - ✅ Require status checks to pass before merging
   - ✅ Require branches to be up to date before merging
   - ✅ Include administrators

## 📝 Repository Structure

Your repository now contains:

```
PvPRankTracker/
├── .github/
│   └── ISSUE_TEMPLATE/
│       ├── bug_report.md
│       └── feature_request.md
├── Core.lua                    # Main addon file
├── RankSystem.lua             # PvP rank calculations
├── CommunityDB.lua            # Community database system
├── NameplateHandler.lua       # Nameplate modifications  
├── RatingFrame.lua            # Personal rating UI
├── APIIntegration.lua         # External API framework
├── PvPRankTracker.toc         # WoW addon metadata
├── README.md                  # Project documentation
├── CHANGELOG.md               # Version history
├── CONTRIBUTING.md            # Contribution guidelines
├── LICENSE                    # License file
├── .gitignore                # Git ignore rules
├── CURSEFORGE_GUIDE.md       # CurseForge upload guide
└── GITHUB_SETUP.md           # This file
```

## 🏷️ Creating Releases

### First Release (v1.0.0)

1. **Create a new release**:
   ```bash
   git tag -a v1.0.0 -m "Release version 1.0.0

   Initial release of PvP Rank Tracker featuring:
   - Nameplate rank display system
   - Personal rating tracker 
   - Community database for rating sharing
   - External API integration framework"
   
   git push origin v1.0.0
   ```

2. **Go to GitHub → Releases → Create a new release**
3. **Fill in release details**:
   - **Tag**: `v1.0.0`
   - **Title**: `PvP Rank Tracker v1.0.0 - Initial Release`
   - **Description**: Copy from CHANGELOG.md
   - **Attach files**: Upload the CurseForge zip file

### Future Releases

For future releases, follow semantic versioning:
```
1.0.0 → 1.0.1 (Bug fixes)
1.0.0 → 1.1.0 (New features)
1.0.0 → 2.0.0 (Breaking changes)
```

## 📊 Repository Management

### Labels for Issues

Create these labels in GitHub → Issues → Labels:

| Label | Color | Description |
|-------|-------|-------------|
| `bug` | `#d73a4a` | Something isn't working |
| `enhancement` | `#a2eeef` | New feature or request |
| `documentation` | `#0075ca` | Improvements to docs |
| `good first issue` | `#7057ff` | Good for newcomers |
| `help wanted` | `#008672` | Extra attention needed |
| `question` | `#d876e3` | Further information requested |
| `wontfix` | `#ffffff` | This will not be worked on |
| `priority-high` | `#f85149` | High priority issue |
| `priority-low` | `#7057ff` | Low priority issue |

### Milestones

Create milestones for version planning:
- **v1.1.0** - Enhanced UI features
- **v1.2.0** - External integrations
- **v2.0.0** - Major architecture update

### Projects (Optional)

Create a project board for tracking development:
1. **Go to Projects → New project**
2. **Choose "Board" template**
3. **Create columns**: Backlog, In Progress, Review, Done
4. **Link issues** to track progress

## 🔄 Workflow Recommendations

### Development Process
1. **Create feature branch** for each new feature
2. **Make changes** and test thoroughly
3. **Create pull request** with description
4. **Code review** (if working with others)
5. **Merge to main** after approval
6. **Create release** when ready

### Commit Message Format
```
type(scope): description

feat(community): add trust system for ratings
fix(nameplate): resolve positioning issues
docs(readme): update installation guide
```

### Branching Strategy
```
main                    # Stable releases
├── develop            # Development integration
├── feature/new-ui     # Feature branches
├── feature/api-fix    # Bug fix branches
└── hotfix/critical    # Emergency fixes
```

## 🌟 Community Building

### README Optimization
Your README.md is already optimized with:
- Clear feature descriptions
- Installation instructions
- Command reference
- FAQ section
- Contributing guidelines

### Community Engagement
1. **Respond to issues** quickly and professionally
2. **Welcome new contributors** warmly
3. **Provide clear feedback** on pull requests
4. **Update documentation** regularly
5. **Share updates** in relevant communities

### Marketing Your Repository
1. **Share on Reddit** (r/wowaddons, r/wow)
2. **Post in WoW communities** and Discord servers
3. **Contact streamers** who might be interested
4. **Cross-post** to WoW Interface forums
5. **Update CurseForge** with GitHub link

## 📈 Analytics and Growth

### GitHub Insights
Monitor your repository's growth through:
- **Stars and watchers** - Community interest
- **Forks** - Developer engagement  
- **Issues and PRs** - User feedback
- **Traffic** - Visitor statistics

### Community Metrics
Track through various channels:
- **CurseForge downloads** - Addon adoption
- **GitHub stars** - Developer interest
- **Community database size** - Active users
- **Issue resolution time** - Support quality

## 🎯 Next Steps

1. ✅ **Set up repository** (you've done this!)
2. 🔄 **Create first release** tag and GitHub release
3. 📢 **Announce on social media** and communities
4. 👥 **Engage with early users** and gather feedback
5. 🚀 **Plan next version** based on user requests

Your GitHub repository is now professional, well-organized, and ready to attract contributors and users!

## 📞 Need Help?

If you need assistance with GitHub setup:
- Check [GitHub Docs](https://docs.github.com/)
- Ask in [GitHub Community](https://github.community/)
- Post in [WoW Addons Discord](https://discord.gg/wowaddons)

Good luck with your project! 🚀