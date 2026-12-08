# EXTRA! Whitepaper

**Version 1.0 · December 2026 · $XRA on BNB Chain · [extra.rip](https://extra.rip)**

Also published at [extra.rip/whitepaper.html](https://extra.rip/whitepaper.html).

## Contents

1. [Abstract](#1-abstract)
2. [Why a tabloid](#2-why-a-tabloid)
3. [The paper](#3-the-paper)
4. [The $XRA token](#4-the-xra-token)
5. [Press Pass](#5-press-pass)
6. [The ad desk](#6-the-ad-desk)
7. [Where the money goes](#7-where-the-money-goes)
8. [Edition of record](#8-edition-of-record)
9. [What the team can and cannot do](#9-what-the-team-can-and-cannot-do)
10. [Security](#10-security)
11. [Roadmap](#11-roadmap)
12. [Official links](#12-official-links)
13. [Risks and disclaimer](#13-risks-and-disclaimer)

## 1. Abstract

EXTRA! is a crypto tabloid that writes itself. Every day it reads live meme-coin market data and prints the result as a newspaper: screaming headlines for the winners, obituaries for the losers, horoscopes for the bagholders.

$XRA is the paper's token on BNB Chain. It is how readers own the press. Holders who lock $XRA unlock reader features, vote on the front page and earn a share of every ad the paper sells. The other half of all ad money is burned. Both rules are enforced by smart contracts with no withdraw function, so the team cannot redirect the money.

## 2. Why a tabloid

Most memecoins are a ticker and a picture. Attention arrives, peaks and leaves, and nothing is left behind when it does. Crypto, meanwhile, produces more drama per hour than any industry on earth, and almost all of it disappears into group chats.

EXTRA! turns that drama into a daily product people want to open, screenshot and share. Each day's edition is new, the same for everyone who reads it that day, and built to be argued about. That gives the token a reason to come back tomorrow, and a business model (advertising) whose proceeds flow back to holders and to the burn.

## 3. The paper

The edition at [extra.rip](https://extra.rip) is rebuilt every day from public market data (CoinGecko meme-coin markets). The numbers are real; the words are satire. Everyone reading on the same UTC day sees the same edition.

| Page | What it is |
|---|---|
| Front page | The day's biggest mover as the lead story, with a halftone "photo", society pages and the market weather |
| Markets | Top gainers and worst performers among meme coins, with price, 24-hour change and market cap |
| Obituaries | The day's biggest losers, plus a monthly R.I.P. for the biggest fall from a recent peak |
| Your stars | Daily crypto horoscopes for all twelve signs |
| Stop the presses | Readers print their own front page, then download it or share it to X |
| Real or Rekt? | A ten-question quiz: half the headlines really happened, half are made up |
| Press pass, Editor's desk, Classifieds | The holder and advertiser features in sections 5 and 6 |

The site installs as an app on phones and desktops, and Subscribers can get browser alerts when one of their coins makes the front page or moves sharply in a day.

## 4. The $XRA token

| | |
|---|---|
| Name | EXTRA! |
| Symbol | XRA |
| Chain | BNB Smart Chain (BEP-20) |
| Max total supply | 80,000,000 XRA |
| Main pool | XRA / USDT on PancakeSwap v3 |
| Token contract | `0x4230d81dcE4A3Cc06f991051539b0256C1DFD6D8` |
| Pool address | `0x72a4907485cc4dc4755ad3a4047d10504b7915fe` |

### Utility

- **Reader tiers.** Locking $XRA in the Press Pass unlocks Subscriber and Press pass features.
- **Voting.** Press pass holders choose the daily front-page lead, weighted by what they have locked.
- **Revenue share.** Half of every ad payment is paid to lockers, pro rata.
- **Advertising currency.** The front-page banner auction and all small ads are paid in $XRA.
- **Burn.** The other half of every ad payment is burned, as is half of every early-exit fee.

### Allocation

| Allocation | Share | XRA | Purpose |
|---|---:|---:|---|
| Press Pass rewards | 27.5% | 22,000,000 | Paid to readers who lock $XRA in the Press Pass, on top of their share of ad money |
| Market maker | 25% | 20,000,000 | Market making on PancakeSwap, including the tokens that seeded the XRA/USDT pool |
| Treasury / development | 14% | 11,200,000 | Building the paper: contracts, servers, data and new pages |
| Airdrop / community | 12.5% | 10,000,000 | Airdrops, quiz prizes, front-page contests and community rewards |
| Marketing & listings | 11% | 8,800,000 | Campaigns, partnerships and exchange listings |
| Team | 10% | 8,000,000 | The editorial board |
| **Total** | **100%** | **80,000,000** | |

Wallet addresses for each allocation and links to any token locks will be listed on the [Tokenomics page](https://extra.rip/#tokenomics) as they are set up.

## 5. Press Pass

*Phase 3.* The Press Pass is a locking contract. Readers lock $XRA for a fixed term, and the amount locked sets their tier, their vote and their share of rewards. Only locked tokens count, so one bag cannot be passed around to unlock several accounts.

| Tier | Locked | What you get |
|---|---|---|
| Reader | 0 | The whole paper, free |
| Subscriber | 8,000 XRA | Your own edition for up to 10 coins, written daily; browser alerts |
| Press pass | 80,000 XRA | Everything above, plus a daily vote on the front-page lead and watermark-free front pages |

- **Terms.** 30, 90 or 180 days. Adding to a position keeps the later unlock date; if the new term ends later, the fee schedule restarts.
- **Rewards.** Every ad payment sends half to the Press Pass, credited to all locks pro rata. On top of that, 27.5% of the supply (22,000,000 XRA) is set aside for Press Pass rewards and paid in through the contract over time. Rewards can be claimed at any time.
- **Early exit.** Withdrawing before the unlock date costs a fee that falls in a straight line from 10% to 0 over the term. Half is burned; half goes to the readers who stayed.
- **Votes.** Only locks made before the voting day began are counted.
- **No owner.** No owner, no admin, no upgrade path. Nobody but the depositor can move a position.

## 6. The ad desk

*Phase 3.* The Front Page contract is the paper's ad desk.

**The front-page banner**
- One banner per day, sold by open on-chain auction in $XRA.
- A new bid must beat the leader by at least 5%. The outbid bidder is refunded in the same transaction.
- Bidding for a day closes at 22:00 UTC the night before; the next two hours are the editor's review window.
- The editor can refuse an ad. The bidder then gets the full amount back and the slot reopens.
- Once the day starts, anyone can settle the auction, and the winning bid is split.

**Small ads.** Classified lines, boxed ads and society-page mentions are priced in US dollars and paid in $XRA at a quote valid for 24 hours. The editor reads every ad first; the advertiser pays only after approval. Links are not allowed.

## 7. Where the money goes

```
Advertisers ──$XRA──▶ Front Page contract ──┬──▶ 50% burned
                                            └──▶ 50% Press Pass ──▶ lockers, pro rata
```

Every payment into the Front Page contract, from the banner auction or from small ads, is split this way when it is settled. Neither contract has a withdraw function. Early-exit fees from the Press Pass follow the same principle: half burned, half to the readers who stayed (burned in full if nobody is left).

## 8. Edition of record

*Phase 3.* Every morning at 00:10 UTC the paper writes a fingerprint (keccak256) of the exact data that day's edition was printed from into the Front Page contract. Each day can be written once and never overwritten. Readers can download the data, hash it themselves and compare the result with BscScan.

## 9. What the team can and cannot do

| Role | Can | Cannot |
|---|---|---|
| Press Pass | Nothing. There is no owner. | Move, freeze or withdraw anyone's lock or rewards |
| Front Page owner | Change the editor address, the publisher address and the minimum bid | Withdraw funds, change the 50/50 split or redirect payments |
| Editor | Refuse a banner ad (the bidder is refunded in full) | Keep any part of a refused bid |
| Publisher | Write the daily edition fingerprint and settle auctions (anyone can settle) | Overwrite a fingerprint once written |

After deployment, ownership of the Front Page contract is intended to move to a multisig wallet.

## 10. Security

- Solidity 0.8.24 on OpenZeppelin libraries (SafeERC20, ReentrancyGuard, Ownable2Step).
- Only the amount actually received is credited; the Front Page rejects payments from tokens that charge a fee on transfer.
- If a refund transfer to an outbid bidder fails, the amount is held for that bidder to claim, so one bidder cannot block an auction.
- A test suite covers locking, rewards, early-exit fees, auctions, refunds, refusals and settlement. Source and tests are in [`contracts/`](contracts).

> **Not audited yet.** The contracts have not had an external audit. Treat them accordingly until one is published.

## 11. Roadmap

**Phase 1 · First edition — Live.** $XRA on BNB Chain; XRA/USDT pool on PancakeSwap v3; extra.rip live with the daily edition, markets, obituaries, horoscopes, make-your-own front page and *Real or Rekt?*; listed on DEX Screener and GeckoTerminal; X and Telegram open.

**Phase 2 · Paperwork — In progress.** Whitepaper, FAQ, roadmap, tokenomics and public GitHub; allocation wallets and locks listed on the site.

**Phase 3 · The press — Next.** Press Pass and Front Page deployed and verified; wallet sign-in, tiers, personal editions and alerts; Editor's desk voting; daily banner auction and classifieds; editions fingerprinted on BNB Chain.

**Phase 4 · Circulation — Later.** Readers' front pages gallery; auctions for the obituary page and horoscopes; Edition No. 100 printed and mailed to the top holders.

## 12. Official links

| | |
|---|---|
| Website | [extra.rip](https://extra.rip) |
| X | [@XRAtoken](https://x.com/XRAtoken) |
| Telegram channel | [t.me/tokenEXTRA](https://t.me/tokenEXTRA) |
| Community chat | [t.me/XRAcommunity](https://t.me/XRAcommunity) |
| DEX Screener | [XRA / USDT](https://dexscreener.com/bsc/0x72a4907485cc4dc4755ad3a4047d10504b7915fe) |
| GeckoTerminal | [XRA / USDT](https://www.geckoterminal.com/bsc/pools/0x72a4907485cc4dc4755ad3a4047d10504b7915fe) |
| BscScan | [Token contract](https://bscscan.com/address/0x4230d81dce4a3cc06f991051539b0256c1dfd6d8) |
| Email | support@extra.rip |

## 13. Risks and disclaimer

$XRA is a memecoin. It has no intrinsic value, carries no rights to profits, dividends or ownership of any company, and comes with no promise of financial return. The ad-revenue share depends entirely on ads actually being sold, and may be zero.

Crypto prices are extremely volatile, liquidity can disappear, and smart contracts can contain bugs. You can lose everything you put in. Rules on crypto assets differ between countries; check that holding $XRA is legal where you live.

The stories in EXTRA! are auto-generated satire based on public market data. They are not news reporting. Nothing here is financial, legal or investment advice.
