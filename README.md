# PvP Rank Tracker

<div align="center">

![WoW Version](https://img.shields.io/badge/WoW-The%20War%20Within%2011.2-blue)
![Version](https://img.shields.io/badge/Version-1.0.0-green)
![License](https://img.shields.io/badge/License-All%20Rights%20Reserved-red)
![Downloads](https://img.shields.io/badge/Downloads-CurseForge-orange)

**A comprehensive World of Warcraft addon that displays PvP ranks on enemy nameplates and tracks personal ratings with an innovative community database system.**

[Download on CurseForge](https://www.curseforge.com/wow/addons/pvp-rank-tracker) • [Report Issues](https://github.com/0kleoo/PvPRankTracker/issues) • [Wiki](https://github.com/0kleoo/PvPRankTracker/wiki)

</div>

## 🎯 Features

### 🏆 Nameplate Rank Display
- **Real-time rank icons** next to enemy player health bars
- **All PvP ranks supported**: Combatant, Challenger, Rival, Duelist, Elite, Gladiator, Legend
- **Color-coded tooltips** showing exact ratings and rank names
- **Smart positioning** that adapts to different nameplate addons

### 📊 Personal Rating Tracker
- **Multi-bracket support**: 2v2, 3v3, Rated BGs, Solo Shuffle
- **Detailed statistics**: Win/loss records, win rates, current ratings
- **Movable UI frame** with drag-and-drop positioning
- **Combat-aware modes**: Full frame outside combat, mini frame during fights

### 🌐 Revolutionary Community Database
> **The game-changer**: Our peer-to-peer rating sharing system

- **🚀 Zero setup required** - Works immediately out of the box
- **🔄 Automatic sharing** - Share ratings with guild members and groups
- **📡 Real-time updates** - See enemy ranks as soon as someone targets them
- **🛡️ Privacy-focused** - Only shares YOUR ratings, never others'
- **📈 Network effects** - Better coverage as more players adopt the addon

### ⚙️ Smart Features
- **Intelligent caching** - 30min API cache, 2hr community cache
- **Rate limiting** - Respects chat channels (30sec cooldowns)
- **Trust system** - Optional validation for shared data
- **Error recovery** - Graceful handling of network issues

## 🚀 Quick Start

### Installation
1. **Download** from [CurseForge](https://www.curseforge.com/wow/addons/pvp-rank-tracker)
2. **Extract** to your WoW addons directory
3. **Enable** in-game and type `/pvprank` for commands

### First Steps
```
/pvprank frame        # Show your personal ratings
/pvprank share        # Share your ratings with guild/group  
/pvprank community    # Check database status
```

**That's it!** The community database starts working immediately.

## 📋 Commands

### Basic Commands
| Command | Description |
|---------|-------------|
| `/pvprank` | Show help menu |
| `/pvprank toggle` | Enable/disable addon |
| `/pvprank frame` | Show/hide rating frame |
| `/pvprank reset` | Reset all settings |

### Community Database
| Command | Description |
|---------|-------------|
| `/pvprank share` | Share ratings now |
| `/pvprank share on/off` | Enable/disable auto-sharing |
| `/pvprank community stats` | View database statistics |
| `/pvprank trust <player> add/remove` | Manage trusted players |
| `/pvprank community clean` | Clean old entries |

### Advanced
| Command | Description |
|---------|-------------|
| `/pvprank api status` | Check API integration status |
| `/pvprank apikey <service> <key>` | Set external API keys |

## 🎮 How It Works

### The Community Database Magic ✨

When you join a guild or group with other addon users:

1. **Your addon automatically shares your current PvP ratings**
2. **You receive ratings from other players using the addon**  
3. **Everyone sees real rank icons on enemy nameplates**
4. **Database grows stronger with each new user**

### Privacy & Security 🔒
- ✅ Only shares **your own** ratings (never others')
- ✅ **Optional trust system** for data validation  
- ✅ **Automatic cleanup** of old/stale entries
- ✅ **Rate-limited** to prevent chat spam

## 🏆 Rank System

| Rank | Rating Range | Color |
|------|-------------|--------|
| **Unranked** | 0-999 | Gray |
| **Combatant I** | 1000-1199 | Bronze |
| **Combatant II** | 1200-1399 | Bronze |
| **Challenger I** | 1400-1599 | Bronze+ |
| **Challenger II** | 1600-1799 | Bronze+ |
| **Rival I** | 1800-1999 | Silver |
| **Rival II** | 2000-2199 | Silver |
| **Duelist** | 2200-2399 | Blue |
| **Elite** | 2400-2699 | Purple |
| **Gladiator** | 2700-2999 | Gold |
| **Legend** | 3000+ | Orange |

## 📊 Expected Coverage

| Scenario | Coverage | Notes |
|----------|----------|-------|
| **Guild Members** | 80-90% | When guild uses addon |
| **PvP Premades** | 70-80% | In organized groups |
| **Random BGs** | 20-30% | Grows over time |
| **Arena Matches** | 60-80% | Higher in competitive brackets |

## 🔧 Development

### Architecture

```
├── Core.lua              # Main addon initialization
├── RankSystem.lua        # PvP rank calculations & thresholds  
├── CommunityDB.lua       # P2P rating database system
├── NameplateHandler.lua  # Nameplate modification engine
├── RatingFrame.lua       # Personal rating UI components
└── APIIntegration.lua    # External API framework
```

### Contributing

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-feature`)
3. **Commit** your changes (`git commit -m 'Add amazing feature'`)
4. **Push** to the branch (`git push origin feature/amazing-feature`)
5. **Open** a Pull Request

## 🔮 Roadmap

### Version 1.1.0
- [ ] Enhanced UI customization options
- [ ] WeakAuras integration templates  
- [ ] Export/import functionality
- [ ] Performance optimizations

### Version 1.2.0
- [ ] Advanced filtering and search
- [ ] Historical rating tracking
- [ ] Cross-server improvements
- [ ] Mobile companion app

## ❓ FAQ

**Q: Do other players need the addon for it to work?**
A: Your personal ratings work immediately. For nameplate ranks, having more guild/group members with the addon provides better coverage.

**Q: Does it impact game performance?**
A: Minimal impact. Uses efficient caching and optimized event handling.

**Q: Is my data secure and private?**
A: Yes. Only shares YOUR ratings when you're in guild/groups. Never shares other players' data.

**Q: Compatible with other addons?**
A: Yes, designed to work alongside popular nameplate addons (ElvUI, KUI, Plater).

## 📞 Support

- **🐛 Bug Reports**: [GitHub Issues](https://github.com/0kleoo/PvPRankTracker/issues)
- **💡 Feature Requests**: [GitHub Discussions](https://github.com/0kleoo/PvPRankTracker/discussions)
- **📖 Documentation**: [Wiki](https://github.com/0kleoo/PvPRankTracker/wiki)

## 📜 License

This project is licensed under All Rights Reserved. See [LICENSE](LICENSE) for details.

---

<div align="center">

**⭐ Star this repo if you find it useful! ⭐**

**The more players who use PvP Rank Tracker, the better it becomes for everyone!**

[Download on CurseForge](https://www.curseforge.com/wow/addons/pvp-rank-tracker) • [Follow Updates](https://github.com/0kleoo/PvPRankTracker/releases)

</div>