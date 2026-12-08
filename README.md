<p align="center"><img src="assets/logo-transparent-256.png" width="160" alt="EXTRA! logo"></p>

# EXTRA! ($XRA) — The Crypto Tabloid

**A newspaper that writes itself.** Every day EXTRA! reads live meme-coin market data and prints it as a tabloid: headlines for the winners, obituaries for the losers, horoscopes for the bagholders. $XRA is the paper's token on BNB Chain.

🗞️ [extra.rip](https://extra.rip) · 📄 [Whitepaper](WHITEPAPER.md) · 📊 [Tokenomics](#tokenomics) · 🗺️ [Roadmap](#roadmap)

## Token

| | |
|---|---|
| Name | EXTRA! |
| Symbol | XRA |
| Chain | BNB Smart Chain (BEP-20) |
| Max total supply | 80,000,000 XRA |
| Contract | [`0x4230d81dcE4A3Cc06f991051539b0256C1DFD6D8`](https://bscscan.com/address/0x4230d81dce4a3cc06f991051539b0256c1dfd6d8) |
| Main pool | XRA / USDT, PancakeSwap v3 · [`0x72a4907485cc4dc4755ad3a4047d10504b7915fe`](https://dexscreener.com/bsc/0x72a4907485cc4dc4755ad3a4047d10504b7915fe) |

This is the only official $XRA contract. The team never DMs first and never asks for seed phrases.

## Tokenomics

| Allocation | Share | XRA |
|---|---:|---:|
| Press Pass rewards | 27.5% | 22,000,000 |
| Market maker | 25% | 20,000,000 |
| Treasury / development | 14% | 11,200,000 |
| Airdrop / community | 12.5% | 10,000,000 |
| Marketing & listings | 11% | 8,800,000 |
| Team | 10% | 8,000,000 |
| **Total** | **100%** | **80,000,000** |

- **Press Pass rewards** — paid to readers who lock $XRA in the Press Pass, on top of their share of ad money.
- **Market maker** — market making on PancakeSwap, including the tokens that seeded the XRA/USDT pool.
- **Treasury / development** — contracts, servers, data and new pages.
- **Airdrop / community** — airdrops, quiz prizes, front-page contests and community rewards.
- **Marketing & listings** — campaigns, partnerships and exchange listings.
- **Team** — the editorial board.

Wallet addresses for each allocation and links to any token locks will be listed on [extra.rip/#tokenomics](https://extra.rip/#tokenomics) as they are set up.

## How it works

- **The paper.** A daily edition built from public market data: front page, markets, obituaries, horoscopes, a make-your-own front page and the *Real or Rekt?* quiz. The numbers are real; the words are satire.
- **Press Pass.** Lock $XRA for 30, 90 or 180 days. What you lock sets your reader tier (Subscriber at 8,000 XRA, Press pass at 80,000 XRA), your vote on the daily lead story, and your share of rewards. Leaving early costs a fee that falls from 10% to 0 over the term: half burned, half to the readers who stayed.
- **The ad desk.** The front-page banner is sold by daily on-chain auction, and small ads are paid in $XRA. Every payment is split on the spot: **50% burned, 50% to Press Pass lockers**.
- **No withdraw function.** Neither contract lets anyone, the team included, take the ad money.

Full details in the [whitepaper](WHITEPAPER.md).

## Contracts

The source of the paper's two contracts is in [`contracts/`](contracts).

| Contract | Summary |
|---|---|
| [`ExtraPressPass.sol`](contracts/contracts/ExtraPressPass.sol) | Locking, tiers, pro-rata rewards and the early-exit fee. No owner, no admin, no upgrade path. |
| [`ExtraFrontPage.sol`](contracts/contracts/ExtraFrontPage.sol) | Daily banner auction, small-ad payments, the 50/50 burn and reward split, and a daily fingerprint of each edition. No withdraw function. |

Solidity 0.8.24 on OpenZeppelin (SafeERC20, ReentrancyGuard, Ownable2Step), with a Hardhat test suite:

```bash
cd contracts
npm install
npx hardhat test
```

Status: written and tested, not yet deployed to mainnet, not yet externally audited. Verified addresses will be added here when they go live.

## Roadmap

**Phase 1 · First edition — Live**
- $XRA deployed on BNB Chain; XRA/USDT pool on PancakeSwap v3
- extra.rip live: daily edition, markets, obituaries, horoscopes, make-your-own front page, *Real or Rekt?*
- Listed on DEX Screener and GeckoTerminal; X, Telegram channel and community chat open

**Phase 2 · Paperwork — Live**
- Whitepaper, FAQ, roadmap and tokenomics published ✓
- Public GitHub ✓
- Allocation wallets and locks listed on the site✓

**Phase 3 · The press — In progress**
- Press Pass and Front Page deployed and verified on BscScan
- Wallet sign-in, reader tiers, personal editions and browser alerts
- Editor's desk voting, daily banner auction and paid classifieds
- Every edition fingerprinted on BNB Chain

**Phase 4 · Circulation — Later**
- Weekly Readers' front pages gallery
- Auctions for the obituary page and the horoscopes
- Edition No. 100: a real print run, mailed to the top holders

## Brand assets

| File | Use |
|---|---|
| [`assets/logo.svg`](assets/logo.svg) | Vector logo with background (also at [extra.rip/logo.svg](https://extra.rip/logo.svg)) |
| [`assets/logo-transparent.svg`](assets/logo-transparent.svg) | Vector logo, transparent background |
| [`assets/logo-256.png`](assets/logo-256.png), [`assets/logo-512.png`](assets/logo-512.png) | PNG with background |
| [`assets/logo-transparent-256.png`](assets/logo-transparent-256.png), [`assets/logo-transparent-512.png`](assets/logo-transparent-512.png) | PNG, transparent background |

## Official links

| | |
|---|---|
| Website | [extra.rip](https://extra.rip) |
| Whitepaper | [extra.rip/whitepaper.html](https://extra.rip/whitepaper.html) |
| X | [@tokenXRA](https://x.com/TokenXRA) |
| Telegram channel | [t.me/tokenEXTRA](https://t.me/tokenEXTRA) |
| Community chat | [t.me/XRAcommunity](https://t.me/XRAcommunity) |
| DEX Screener | [XRA / USDT](https://dexscreener.com/bsc/0x72a4907485cc4dc4755ad3a4047d10504b7915fe) |
| GeckoTerminal | [XRA / USDT](https://www.geckoterminal.com/bsc/pools/0x72a4907485cc4dc4755ad3a4047d10504b7915fe) |
| BscScan | [Token contract](https://bscscan.com/address/0x4230d81dce4a3cc06f991051539b0256c1dfd6d8) |
| Email | support@extra.rip |

## Disclaimer

$XRA is a memecoin with no intrinsic value and no expectation of financial return. Crypto is volatile and you can lose everything you put in. The stories in EXTRA! are auto-generated satire based on public market data, not news reporting or financial advice.

## License

Contract source: [MIT](LICENSE).
