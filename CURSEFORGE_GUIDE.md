# CurseForge Submission & Update Guide

## 📦 Initial CurseForge Submission

### Step 1: Prepare Your Addon Package
Your addon is ready for CurseForge! The `PvPRankTracker_Release/` folder contains:
- ✅ `PvPRankTracker.toc` - Properly formatted TOC file
- ✅ `Core.lua` - Main addon file (simplified version)
- ✅ All required Lua files
- ✅ `README.md` - CurseForge-optimized description
- ✅ `CHANGELOG.md` - Version history

### Step 2: Create CurseForge Project
1. **Go to CurseForge**: Visit https://www.curseforge.com/wow/addons
2. **Click "Create Project"** (requires account)
3. **Choose "World of Warcraft"** as game
4. **Select "Add-On"** as project type

### Step 3: Fill Project Information
```
Name: PvP Rank Tracker
Summary: Display PvP ranks on nameplates with community database sharing
Category: PvP
Tags: pvp, nameplates, ratings, arena, battlegrounds
Game Versions: World of Warcraft (Retail) - 11.0.2, 11.2.0+
```

### Step 4: Upload Files
1. **Zip your addon**: Create `PvPRankTracker-1.0.0.zip` containing all files
2. **Upload to CurseForge**: Use their file upload system
3. **Set Release Type**: "Release" (stable)
4. **Game Version**: Select 11.0.2 and newer
5. **Description**: Use your README.md content

## 🔄 Updating Your Addon for New WoW Versions

### When New WoW Version Releases (e.g., 11.5)

#### Method 1: Simple TOC Update (Most Common)
If no major API changes:
1. **Update TOC file**:
   ```toc
   ## Interface: 110500  # Change from 110200 to 110500
   ## Version: 1.0.1     # Increment version
   ```

2. **Update changelog**:
   ```markdown
   ## [1.0.1] - 2024-XX-XX
   - Updated for WoW 11.5 compatibility
   - No functional changes
   ```

3. **Upload to CurseForge** as new file version

#### Method 2: Code Updates Required
If WoW API changes affect your addon:
1. **Test on PTR** (Public Test Realm) if available
2. **Update code** for any API changes
3. **Update TOC interface number**
4. **Increment version number** (e.g., 1.1.0 for feature changes)
5. **Update changelog** with detailed changes

### CurseForge Update Process

1. **Login to CurseForge**
2. **Go to your project** (PvP Rank Tracker)
3. **Click "Files" tab**
4. **Click "Upload File"**
5. **Upload new zip** with updated version
6. **Set proper game version** support
7. **Add changelog** describing changes
8. **Publish**

### Version Numbering Strategy
```
1.0.0 - Initial release
1.0.1 - Bug fixes, WoW version updates
1.1.0 - New features, minor additions
2.0.0 - Major changes, breaking changes
```

### Automated Updates (Advanced)
Consider using:
- **GitHub Actions** - Automated CurseForge uploads
- **packager** - CurseForge's official tool
- **CI/CD pipelines** - For larger projects

## 🎯 CurseForge Best Practices

### Description Tips
- **Use your README.md** as base but optimize for CurseForge audience
- **Include screenshots** (create in-game screenshots)
- **Highlight unique features** (community database is your selling point)
- **Add FAQ section** for common questions

### Tags & Categories
- **Primary Category**: PvP
- **Tags**: pvp, arena, battlegrounds, nameplates, ratings, ui
- **License**: All Rights Reserved (or your choice)

### Screenshots Needed
1. **Nameplate with rank icons** - Show the main feature
2. **Personal rating frame** - Display the UI
3. **Configuration commands** - Show `/pvprank` output
4. **Community stats** - Show database working

### File Organization
```
PvPRankTracker-1.0.0.zip
├── PvPRankTracker/
│   ├── PvPRankTracker.toc
│   ├── Core.lua
│   ├── RankSystem.lua
│   ├── CommunityDB.lua
│   ├── NameplateHandler.lua
│   ├── RatingFrame.lua
│   ├── APIIntegration.lua
│   ├── README.md
│   └── CHANGELOG.md
```

## 📈 Post-Release Strategy

### Promotion
1. **Share in WoW communities** - Reddit, Discord servers
2. **Guild promotion** - Get your guild to use it
3. **Streamer outreach** - Contact PvP streamers
4. **Community feedback** - Respond to comments quickly

### Maintenance Schedule
- **Patch Days**: Update within 24-48 hours
- **PTR Testing**: Test on PTR when available  
- **Bug Reports**: Address within a week
- **Feature Requests**: Evaluate and plan updates

### Growth Metrics
- **Downloads** - Track via CurseForge analytics
- **Community Database Size** - Monitor via `/pvprank community stats`
- **User Feedback** - Comments and ratings
- **Bug Reports** - Issues reported

## 🚀 Your Addon is Ready!

### Why Your Addon Will Succeed
1. **Solves Real Problem** - PvP rank visibility is highly desired
2. **Innovative Solution** - Community database is unique approach  
3. **Works Immediately** - No complex setup required
4. **Network Effects** - Gets better with more users
5. **Professional Quality** - Clean code and documentation

### Expected Timeline
- **Week 1**: Initial downloads from early adopters
- **Month 1**: Guild adoption and community growth
- **Month 3**: Established user base with strong database
- **Month 6**: Popular addon in PvP community

### Success Indicators
- ✅ 1,000+ downloads in first month
- ✅ 4+ star rating on CurseForge
- ✅ Active community database with 100+ players
- ✅ Feature requests and community engagement

## 📞 Support & Maintenance

### User Support Channels
1. **CurseForge Comments** - Primary support channel
2. **GitHub Issues** - Technical bug reports
3. **Discord** - Community discussions
4. **In-game** - Guild and group support

### Common Update Scenarios
1. **WoW Patch**: Update interface number
2. **API Changes**: Adapt to WoW API modifications
3. **Bug Fixes**: Address user-reported issues
4. **Feature Requests**: Popular community requests

---

**Your PvP Rank Tracker addon is polished, professional, and ready for CurseForge success! 🏆**

The community database feature is genuinely innovative and will create strong network effects as more players adopt it. Good luck with your submission!