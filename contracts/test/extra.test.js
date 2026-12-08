const { expect } = require("chai");
const { ethers } = require("hardhat");
const { time, loadFixture } = require("@nomicfoundation/hardhat-network-helpers");

const E = (n) => ethers.parseEther(String(n));
const DAY = 86400;
const DEAD = "0x000000000000000000000000000000000000dEaD";

async function deploy() {
  const [owner, editor, alice, bob, carol, dave] = await ethers.getSigners();
  const tok = await (await ethers.getContractFactory("MockExtra")).deploy();
  const pass = await (await ethers.getContractFactory("ExtraPressPass")).deploy(tok);
  const front = await (await ethers.getContractFactory("ExtraFrontPage")).deploy(tok, pass, editor.address, E(1000));
  for (const u of [alice, bob, carol, dave]) {
    await tok.transfer(u.address, E(10_000_000));
    await tok.connect(u).approve(pass, ethers.MaxUint256);
    await tok.connect(u).approve(front, ethers.MaxUint256);
  }
  return { tok, pass, front, owner, editor, alice, bob, carol, dave };
}
const today = async () => BigInt(Math.floor((await time.latest()) / DAY));

describe("ExtraPressPass", () => {
  it("locks only for 30/90/180 days and reports the position", async () => {
    const { pass, alice } = await loadFixture(deploy);
    await expect(pass.connect(alice).lock(E(100), 31)).to.be.revertedWithCustomError(pass, "BadTerm");
    await expect(pass.connect(alice).lock(0, 30)).to.be.revertedWithCustomError(pass, "ZeroAmount");
    await pass.connect(alice).lock(E(100_000), 90);
    const p = await pass.positionOf(alice);
    expect(p.amount).to.equal(E(100_000));
    expect(p.unlockAt - p.start).to.equal(90n * BigInt(DAY));
    expect(p.feeBps).to.equal(1000n);
    expect(await pass.totalLocked()).to.equal(E(100_000));
  });

  it("fee falls in a straight line to zero", async () => {
    const { pass, alice } = await loadFixture(deploy);
    await pass.connect(alice).lock(E(1000), 30);
    await time.increase(15 * DAY);
    expect(await pass.earlyFeeBps(alice)).to.be.closeTo(500n, 1n);
    await time.increase(15 * DAY);
    expect(await pass.earlyFeeBps(alice)).to.equal(0n);
  });

  it("adding with a shorter term keeps the later unlock; a longer term restarts the schedule", async () => {
    const { pass, alice } = await loadFixture(deploy);
    await pass.connect(alice).lock(E(1000), 180);
    const first = await pass.positionOf(alice);
    await pass.connect(alice).lock(E(1000), 30);
    const second = await pass.positionOf(alice);
    expect(second.unlockAt).to.equal(first.unlockAt);
    expect(second.start).to.equal(first.start);
    expect(second.lastLockAt).to.be.gt(first.lastLockAt);
    expect(second.amount).to.equal(E(2000));
  });

  it("splits rewards pro rata, including to late lockers only from when they joined", async () => {
    const { tok, pass, alice, bob, carol } = await loadFixture(deploy);
    await pass.connect(alice).lock(E(1000), 30);
    await tok.connect(carol).approve(pass, ethers.MaxUint256);
    await pass.connect(carol).notifyReward(E(300)); // all to alice
    await pass.connect(bob).lock(E(2000), 30);
    await pass.connect(carol).notifyReward(E(300)); // 100 alice, 200 bob
    expect(await pass.pendingRewards(alice)).to.be.closeTo(E(400), 10n);
    expect(await pass.pendingRewards(bob)).to.be.closeTo(E(200), 10n);
    const before = await tok.balanceOf(alice);
    await pass.connect(alice).claim();
    expect((await tok.balanceOf(alice)) - before).to.be.closeTo(E(400), 10n);
    await expect(pass.connect(alice).claim()).to.be.revertedWithCustomError(pass, "ZeroAmount");
  });

  it("early exit: pays fee, half burned, half to those who stayed; matured exit is free", async () => {
    const { tok, pass, alice, bob } = await loadFixture(deploy);
    await pass.connect(alice).lock(E(10_000), 30);
    await pass.connect(bob).lock(E(10_000), 30);
    const deadBefore = await tok.balanceOf(DEAD);
    const aBefore = await tok.balanceOf(alice);
    const tx = await pass.connect(alice).withdraw(); // ~10% fee
    const got = (await tok.balanceOf(alice)) - aBefore;
    expect(got).to.be.closeTo(E(9000), E(1));
    const fee = E(10_000) - got;
    expect((await tok.balanceOf(DEAD)) - deadBefore).to.equal(fee / 2n);
    expect(await pass.pendingRewards(bob)).to.be.closeTo(fee - fee / 2n, 10n);
    await expect(tx).to.emit(pass, "Withdrawn");
    expect(await pass.totalLocked()).to.equal(E(10_000));

    await time.increase(30 * DAY);
    const bBefore = await tok.balanceOf(bob);
    await pass.connect(bob).withdraw();
    expect((await tok.balanceOf(bob)) - bBefore).to.be.closeTo(E(10_000) + fee - fee / 2n, 10n);
    await expect(pass.connect(bob).withdraw()).to.be.revertedWithCustomError(pass, "NothingLocked");
  });

  it("burns rewards and fees when nobody is left to receive them", async () => {
    const { tok, pass, alice, carol } = await loadFixture(deploy);
    const d0 = await tok.balanceOf(DEAD);
    await pass.connect(carol).notifyReward(E(50));
    expect((await tok.balanceOf(DEAD)) - d0).to.equal(E(50));
    await pass.connect(alice).lock(E(1000), 30);
    await pass.connect(alice).withdraw();
    expect(await tok.balanceOf(pass)).to.equal(0n);
  });

  it("stays solvent through many users and actions", async () => {
    const { tok, pass, alice, bob, carol, dave } = await loadFixture(deploy);
    const users = [alice, bob, carol, dave];
    for (let i = 0; i < 24; i++) {
      const u = users[i % 4];
      const p = await pass.positionOf(u);
      if (i % 5 === 3 && p.amount > 0n) await pass.connect(u).withdraw();
      else await pass.connect(u).lock(E(1000 + i * 37), [30, 90, 180][i % 3]);
      await pass.connect(users[(i + 1) % 4]).notifyReward(E(13 + i));
      await time.increase(3 * DAY);
    }
    let owed = 0n;
    for (const u of users) owed += (await pass.lockedOf(u)) + (await pass.pendingRewards(u));
    expect(await tok.balanceOf(pass)).to.be.gte(owed);
    await time.increase(200 * DAY);
    for (const u of users) if ((await pass.lockedOf(u)) > 0n) await pass.connect(u).withdraw();
    expect(await tok.balanceOf(pass)).to.be.lt(10n ** 9n); // rounding dust only (< 1e-9 token)
  });
});

describe("ExtraFrontPage", () => {
  const H = (s) => ethers.keccak256(ethers.toUtf8Bytes(s));

  it("runs an auction: min bid, 5% raise, instant refund of the outbid leader", async () => {
    const { tok, front, alice, bob } = await loadFixture(deploy);
    const d = (await today()) + 2n;
    await expect(front.connect(alice).bid(d, E(999), H("a"))).to.be.revertedWithCustomError(front, "BidTooLow");
    await front.connect(alice).bid(d, E(1000), H("a"));
    expect(await front.nextMinBid(d)).to.equal(E(1050));
    await expect(front.connect(bob).bid(d, E(1049), H("b"))).to.be.revertedWithCustomError(front, "BidTooLow");
    const aBefore = await tok.balanceOf(alice);
    await expect(front.connect(bob).bid(d, E(1050), H("b"))).to.emit(front, "Bid").withArgs(d, bob.address, E(1050), H("b"), alice.address, E(1000));
    expect((await tok.balanceOf(alice)) - aBefore).to.equal(E(1000));
    const s = await front.slots(d);
    expect(s.bidder).to.equal(bob.address);
    expect(await tok.balanceOf(front)).to.equal(E(1050));
  });

  it("only takes bids for tomorrow up to 7 days ahead, and closes 2h before the day", async () => {
    const { front, alice } = await loadFixture(deploy);
    const t = await today();
    await expect(front.connect(alice).bid(t, E(1000), H("x"))).to.be.revertedWithCustomError(front, "BadDay");
    await expect(front.connect(alice).bid(t + 8n, E(1000), H("x"))).to.be.revertedWithCustomError(front, "BadDay");
    await time.increaseTo(Number((t + 1n) * BigInt(DAY)) - 2 * 3600);
    await expect(front.connect(alice).bid(t + 1n, E(1000), H("x"))).to.be.revertedWithCustomError(front, "BiddingClosed");
    await front.connect(alice).bid(t + 2n, E(1000), H("x"));
  });

  it("editor can only refund: reject returns the full bid and reopens the slot", async () => {
    const { tok, front, editor, alice, bob } = await loadFixture(deploy);
    const d = (await today()) + 1n;
    await front.connect(alice).bid(d, E(5000), H("spam"));
    await expect(front.connect(bob).reject(d)).to.be.revertedWithCustomError(front, "NotEditor");
    const before = await tok.balanceOf(alice);
    await expect(front.connect(editor).reject(d)).to.emit(front, "Rejected").withArgs(d, alice.address, E(5000), H("spam"));
    expect((await tok.balanceOf(alice)) - before).to.equal(E(5000));
    expect(await tok.balanceOf(front)).to.equal(0n);
    expect(await front.nextMinBid(d)).to.equal(E(1000));
  });

  it("settles after the day starts: 50% burned, 50% to Press Pass lockers; then no reject", async () => {
    const { tok, pass, front, editor, alice, bob, carol } = await loadFixture(deploy);
    await pass.connect(carol).lock(E(1_000_000), 90);
    const d = (await today()) + 1n;
    await front.connect(alice).bid(d, E(1000), H("a"));
    await front.connect(bob).bid(d, E(2000), H("b"));
    await expect(front.settle(d)).to.be.revertedWithCustomError(front, "NotStarted");
    await time.increaseTo(Number(d * BigInt(DAY)));
    const d0 = await tok.balanceOf(DEAD);
    await expect(front.connect(alice).settle(d)).to.emit(front, "Settled").withArgs(d, bob.address, E(2000), E(1000), E(1000));
    expect((await tok.balanceOf(DEAD)) - d0).to.equal(E(1000));
    expect(await pass.pendingRewards(carol)).to.be.closeTo(E(1000), 10n);
    await expect(front.settle(d)).to.be.revertedWithCustomError(front, "AlreadySettled");
    await expect(front.connect(editor).reject(d)).to.be.revertedWithCustomError(front, "AlreadySettled");
    expect(await tok.balanceOf(front)).to.equal(0n);
  });

  it("small ads: paid once per id, split 50/50", async () => {
    const { tok, pass, front, alice, carol } = await loadFixture(deploy);
    await pass.connect(carol).lock(E(1000), 30);
    const id = H("extra-ad:abcd1234");
    await expect(front.connect(alice).payAd(id, E(400))).to.emit(front, "AdPaid").withArgs(id, alice.address, E(400), E(200), E(200));
    await expect(front.connect(alice).payAd(id, E(400))).to.be.revertedWithCustomError(front, "AlreadyPaid");
    expect(await pass.pendingRewards(carol)).to.be.closeTo(E(200), 10n);
    expect(await front.totalBurned()).to.equal(E(200));
  });

  it("edition ledger: publisher only, once per day, never in the future", async () => {
    const { front, editor, alice, owner } = await loadFixture(deploy);
    const t = await today();
    await expect(front.connect(alice).publish(t, H("e"))).to.be.revertedWithCustomError(front, "NotPublisher");
    await expect(front.connect(editor).publish(t + 1n, H("e"))).to.be.revertedWithCustomError(front, "BadDay");
    await front.connect(editor).publish(t, H("e"));
    await expect(front.connect(editor).publish(t, H("f"))).to.be.revertedWithCustomError(front, "AlreadyPublished");
    expect(await front.editions(t)).to.equal(H("e"));
    await front.connect(owner).setPublisher(alice.address);
    await front.connect(alice).publish(t - 1n, H("g"));
  });

  it("owner settings are owner-only, and there is no way to withdraw funds", async () => {
    const { front, alice } = await loadFixture(deploy);
    await expect(front.connect(alice).setEditor(alice.address)).to.be.revertedWithCustomError(front, "OwnableUnauthorizedAccount");
    await expect(front.connect(alice).setMinBid(1)).to.be.revertedWithCustomError(front, "OwnableUnauthorizedAccount");
    const fns = front.interface.fragments.filter((f) => f.type === "function").map((f) => f.name);
    expect(fns.some((n) => /withdraw|sweep|rescue/i.test(n))).to.equal(false);
  });

  it("a refund that can't be delivered is parked, not blocking the auction", async () => {
    const { tok, front, alice, bob } = await loadFixture(deploy);
    // a token that refuses transfers to alice
    const Bad = await ethers.getContractFactory("BlockingToken");
    const bad = await Bad.deploy();
    const pass2 = await (await ethers.getContractFactory("ExtraPressPass")).deploy(bad);
    const front2 = await (await ethers.getContractFactory("ExtraFrontPage")).deploy(bad, pass2, bob.address, 1);
    for (const u of [alice, bob]) { await bad.mint(u.address, E(100)); await bad.connect(u).approve(front2, ethers.MaxUint256); }
    const d = (await today()) + 1n;
    await front2.connect(alice).bid(d, E(1), H("a"));
    await bad.block(alice.address);
    await expect(front2.connect(bob).bid(d, E(2), H("b"))).to.emit(front2, "RefundQueued").withArgs(alice.address, E(1));
    expect(await front2.refunds(alice)).to.equal(E(1));
    await bad.block(ethers.ZeroAddress);
    await front2.connect(alice).claimRefund();
    expect(await bad.balanceOf(alice)).to.equal(E(100));
  });
});
