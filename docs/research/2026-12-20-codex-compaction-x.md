# Codex context window and compaction: what people on X are saying (as of 20 Dec 2026)

Snapshot of public posts and documentation collected on 20 December 2026 (UTC).
The recommendations, feature flags and prices below are historical claims, not
settings to apply. In particular, Sol observations and API prices do not establish
Astra subscription behavior. See the [local study](2026-12-20-codex-compaction-sessions.md)
and [current decision](../codex-compaction.md) for how we used this material.

## TL;DR

- **1. Is Tibo's "the default is specially tuned" advice still the case?** Mostly yes. Tibo (Thibault Sottiaux, @thsottiaux, Codex & ChatGPT at OpenAI) has kept saying the default is tuned on purpose. He said so on 12–13 Jul, 16–17 Aug and 10 Oct 2026. But the reason he gives is mainly **cost and usage**, not quality. On 13 Jul he wrote that "the quality of the overall output is similar across context lengths above 272k". The defaults have since changed **by model**:
  - On 11 Oct he raised the default for **GPT-6.1 Sol to 500k** (from 272k), and Sol is still at 500k.
  - **GPT-6.3 Astra is back at 272k** by default in Codex.
  - The most you can set for either is **872,000**.
  - I found no new Tibo statement on compaction or context since 11 Oct. Users are still asking him about it (11, 18 and 20 Dec), with no visible answer.
- **2. What people say about compaction:** The loudest complaint is that Astra's default is too small, so Codex compacts too often. The next complaints are that compaction is slow and blocks the session, and that it loses detail: plans, skills, and the reason behind earlier fixes. There are also bug reports: compaction loops, growth instead of shrinkage, and quota drained during compaction. A smaller group says Codex compaction is good and defends the default.
- **3. What people set:** The most shared tip right now is **`model_context_window = 872000`**, which shows about 828k usable. The popular middle ground is **~400k window / 360k compaction**, from Brandon Galang's 7 Sep tip. Some keep the defaults or stay at **272000 / 240000** to avoid the 272k pricing cliff on the API. A minority deliberately compact **earlier** (150k, 122.4k, 180k, even 60k). A newer trend is to leave the threshold alone and turn on **background (async) compaction** or post-turn compaction, so the wait doesn't block the session.

---

## Background: the settings and current defaults

Sources: OpenAI's Codex models page (https://developers.openai.com/codex/models) and X posts that cite the bundled CLI model catalog.

| Model | Default context in Codex | Max via `model_context_window` |
| --- | --- | --- |
| GPT-6.3 Astra | 272,000 | 872,000 |
| GPT-6.2 Sol | 500,000 | 872,000 |
| GPT-6.1 Sol (raised 11 Oct) | 500,000 | 872,000 |
| GPT-6.2 Astra | 272,000 | 872,000 |

OpenAI models page, verbatim: "Default context in Codex 272,000 tokens" (GPT-6.3 Astra) and "Default context in Codex 500,000 tokens" (GPT-6.2 Sol). Also: "To increase the context window for GPT-6.3 Astra or GPT-6.2 Sol in Codex, set `model_context_window` in `config.toml`. The setting supports up to 872,000 tokens for either model."

Why people quote 258k: Codex treats about 95% of the window as usable, so 272,000 × 0.95 ≈ 258,400 shows up in `/status`. Auto-compaction fires at about 90% of the window, which is about 244,800 on the 272k default. 872,000 × 0.95 ≈ 828,400, which is the "828k" people report after raising the window.

Relevant `~/.codex/config.toml` keys, as named in X posts and GitHub:
- `model_context_window`: the context budget. Raising it also raises the default compaction point.
- `model_auto_compact_token_limit`: the token count that triggers auto-compaction. A value above 90% of the window is clamped.
- `model_post_turn_compact_threshold_percent`: compact after a turn ends once context reaches this % of the window. Off by default.
- `[features] async_compaction = { enabled = true, model_async_compact_threshold_percent = 65 }`: background compaction (added in openai/codex PR #53595, off by default, threshold default 65%).
- `[features.context_management] experimental_mode = true`: Astra's experimental "notes + searchable history" context management. Off by default at launch in September.

---

## 1. Tibo's original remarks, and whether they still hold

### Original remarks (Jul–Aug 2026)

**12 Jul 2026**, reply to a Chinese post suggesting `model_context_window = 272000` + `model_auto_compact_token_limit = 240000` to cut token use.
https://x.com/thsottiaux/status/2076201049086648705
> @mylifcc This is not correct. Do not do this if you do not understand exactly what you are doing.
>
> We do not charge extra above 270k context and the context threshold has been tuned for GPT 5.6 Sol to be perfect at the default limit.

**13 Jul 2026**, reply to Theo's thread about usage being burned. Note that he frames the default around **cost**, and says quality is **similar** above 272k:
https://x.com/thsottiaux/status/2076543065045795309
> (1) is not correct, it is not due to 2X charging after 272k context, we don't charge for longer context on the subscription for GPT 5.6 Sol as we control all the settings. It is due to something else, which I will attempt to explain below.
>
> The overall trajectory length, which is the total some of all context windows across compactions, changes little based on the reasoning effort. Similarly the quality of the overall output is similar across context lengths above 272k. The benefits of higher context lengths are mostly overall speed (as you don't wait for compaction), ability to deal with humongously large input and potentially cost if the system is well tuned and you hit your cache perfectly.
>
> The actual reason is the what you can see depicted in the chart below, which is the difference in the orange line and the blue line. It is caused by overall cost of cache reads going up with the size of the context being shuffled back and forth between toolcalls. The sweet spot in terms of cost is therefore not necessarily to use the maximum possible context length.
>
> What we're working on is tuning the system differently so that we can go back higher without it resulting in higher usage being charged. Hope this clarifies a bit.

**16 Aug 2026**, the official how-to for 1M context:
https://x.com/thsottiaux/status/2089082893804896524
> Here is how to enable a 1M-token context window in Codex for GPT-5.6 Sol.
>
> Even though we have tuned the context limit in Codex to be set optimally when it comes to performance and cost, this is a common ask, so here it is documented.
>
> [...]
>
> ```
> model = "gpt-5.6-sol"
> model_context_window = 1000000
> model_auto_compact_token_limit = 900000
> ```
>
> The first setting selects the model. The second tells Codex to use a one-million-token context budget. The third starts automatic history compaction around 900,000 tokens, leaving some headroom. [...]
>
> Have fun, but also know that we tuned the default carefully!

**17 Aug 2026**, follow-up saying 1M now also works on ChatGPT subscriptions:
https://x.com/thsottiaux/status/2089143488696705077
> GPT-5.6 Sol 1M in Codex. This used to only work for API keys, but we just flipped the switch and works for usage through ChatGPT accounts now too.
>
> The same warning applies, there is a reason the current context length is the default, we have tuned it to ~perfection. But you do you!

**What the remarks establish:** Tibo did say the defaults are tuned and that you can override them. His stated reasons were "performance and cost", and on 13 Jul he said quality was similar above 272k. I did not find a Tibo post saying that raising the window causes **quality regressions** specifically. The "quality" worry on X comes mostly from other people, for example context rot at large windows and compaction summaries losing detail.

### Later official statements

**10 Oct 2026**, reply in a thread about Claude Code's `/autocompact 400k`:
https://x.com/thsottiaux/status/2108778939057664357
> @rohit3a Folks. Why do you think we picked 300k for context length for Codex.
>
> We ran the numbers and it's better. We can run it at 1M too but it would just cost more of the usage. Good defaults are important.

**11 Oct 2026**, "Day 7" of the 28-day shipping streak. He raised Sol's default, still calling it a tested sweet spot:
https://x.com/thsottiaux/status/2109430343346581527
> Day 7/
>
> We have increased default context length for GPT-6.1 Sol to 500k when used through Codex & Work, up from 272k or an ~ 80% increase.
>
> We will go higher in the future, but it helps reduce occurrence of compactions and with tasks that require keeping a lot of context and nuance over periods of time. It was carefully tested and is the new sweet spot for most of our users. You can still override it if you want to be higher our lower, with maximum context length of GPT-6.1 Sol of 1M.

Same thread, 11 Oct 2026:
https://x.com/thsottiaux/status/2109430894604026039
> With this change, we are not charging long context fees for GPT-6.1 Sol when drawing usage from the subscription.

**Since then:** I read Tibo's own posts from 30 Jun to 20 Dec 2026. None after 11 Oct discuss the context window or compaction. Astra stayed at a 272k default (6.2 Astra and now 6.3 Astra). On 11 Dec someone asked him why the default was "258k again":
https://x.com/KVoladores/status/2131523803021021273
> @thsottiaux @thsottiaux what's with context window? we have 258k again by default in codex. not a problem if thats more effective - earlier issues of 6 series could be caused of context garbage and rare compaction

More open questions to him, with no reply found:
- 13 Dec: "The default context window size for Astra-6.3 in Codex is still 258k. Is this still the most recommended setting given the advancements in model ability?" https://x.com/ein_ops/status/2132226852282650762
- 14 Dec: "recommended context window? Still 272K?" https://x.com/Pardinus_/status/2132500434199912778
- 20 Dec: "Would you stick with the default?" (asking whether an 872k window costs more) https://x.com/OlaSundell/status/2134643619344634299

**Related official view from the Codex team.** Eric Provencher (@pvncher, Codex DX at OpenAI), 18 Sep 2026, on replacing the built-in compaction:
https://x.com/pvncher/status/2100918428588527947
> Aside from what Theo pointed out, that jev doesn't have the reasoning trace as context for why a tool was called, models are trained on their compaction strategy very deeply.
>
> Even if your idea is good, it will underperform vs what it was trained to use well.

### Answer to question 1

- **The stance hasn't changed.** Tibo still defended tuned defaults on 10 Oct ("Good defaults are important").
- **But the number has moved for Sol.** Sol's default went from 272k to 500k on 11 Oct, "carefully tested", and it is still 500k.
- **Astra is still at 272k** (258k usable), and people are still complaining about it in December.
- **His reasoning is mainly cost and usage**, from cache reads on large contexts. He did not claim quality drops above 272k; on 13 Jul he said quality was similar.
- **There is no statement from Tibo on Astra's 272k default.** Treat "272k is still the tuned sweet spot for Astra" as unconfirmed by him.
- **The ceiling changed.** The 1M override Tibo documented in August is now capped at 872,000 (about 828k usable).

---

## 2. What people on X say about Codex compaction

### "It compacts too often" (the dominant complaint, Dec 2026)

**13 Dec 2026**, @Angaisb_ (184 likes):
https://x.com/Angaisb_/status/2132179996642873564
> They should make 400k tokens the default compaction limit in Codex, with 258k tokens it compacts way too often

**16 Dec 2026**, @CtrlAltDwayne:
https://x.com/CtrlAltDwayne/status/2133042725260050629
> The compacting with GPT-6.3 Astra is OUT OF CONTROL.

**19 Dec 2026**, @DannyDeng111 (translated from Chinese):
https://x.com/DannyDeng111/status/2134247934099374509
> Asking friends who use Codex: why is its default auto-compaction 258k? I used to use Claude Code, which defaulted to 1M earlier and only changed to 400k after an update. What value is generally appropriate? I've set mine to 400k like Claude Code for now, not sure if that's OK?

**20 Dec 2026**, @DerangedBytes:
https://x.com/DerangedBytes/status/2134611105439715764
> @OpenAI why do i have to wait 48 fucking minutes for a context compaction in codex ? What exactly made you think forcing a context compaction every 3 messages was a good idea. Do you think losing half my day waiting on context compaction is smart ?

**22 Nov 2026**, @haruharu1298945:
https://x.com/haruharu1298945/status/2124438740059967549
> @thsottiaux I'm running a personal project on gpt-6.2-astra, and the 258k context window triggers frequent compaction.Given my project's scope, 258k is starting to feel limiting. I'd love to see it expanded to match sol's size.

**27 Sep 2026**, @AnthonyBerlin, compaction happening earlier than expected:
https://x.com/AnthonyBerlin/status/2104197091106963725
> @thsottiaux Why is compaction happening with 25% context left so often? Why call it 258k context window when in reality it is more like 195k? I don't understand why it keeps compacting when there is so much left.

**13 Dec 2026**, @connorbescos, on T3 Code:
https://x.com/connorbescos/status/2131959105514569740
> @theo I've been noticing significantly more compaction using GPT-6.3 Astra in T3 Code, so I had Codex audit all 74 of my local sessions.
>
> We found 3,264 compactions in T3, with 97.8% of consecutive compactions happening after just a single tool call.

### Compaction is slow and blocks the session

**18 Dec 2026**, @mkagenius, recommending background compaction:
https://x.com/mkagenius/status/2133811830472712335
> @lakaze_ @theo Yeah, I measured 10+ hours just myself waiting for compaction in sync
>
> here's the copy-paste since lot of people are bookmarking this:
>
> [features]
> async_compaction = { enabled = true, model_async_compact_threshold_percent = 65 }
> async_compaction_root_only = true
>
> (also dropped model_auto_compact_token_limit = 150000).

**13 Sep 2026**, @DavidOndrej1 (47 likes): "the Codex compaction is SO SLOW..." https://x.com/DavidOndrej1/status/2099070569874415626

**4 Oct 2026**, @theodorebeers: quality after compaction is better than before, but it is slow.
https://x.com/theodorebeers/status/2106688005175943390
> @Sneakyness Compaction has gotten significantly slower, in Codex CLI at least. With Astra medium I often see it take 2–3 minutes (iirc). I also think it's "better" in terms of context quality post-compaction than it was a couple months ago, but the slowness is peculiar.

**13 Oct 2026**, @stalkermustang (514 likes), feature request: "Codex feature request: Ultrafast but only for compaction." https://x.com/stalkermustang/status/2110047608341151777

**13 Dec 2026**, @Moonrise3357:
https://x.com/Moonrise3357/status/2132104169305915398
> Hey Tibo! I'm a CG artist on Pro 20x, and GPT-6.3 Astra has blown me away! Waiting for context compaction in Codex often breaks my creative flow. Could we have seamless, automatic background compaction so we can keep working without interruption? 🙌

**19 Dec 2026**, @altemore, on background compaction:
https://x.com/altemore/status/2134281677027312080
> I've been heavily using 6.3 Astra, enabled background compaction cause having Astra do the compaction takes way too long so also tested some other compaction models and looked like 6.2 sol low was faster while keeping quality [...]

### Detail lost after compaction

**22 Nov 2026**, @SolipsRenatus, the plan got lost:
https://x.com/SolipsRenatus/status/2124651574593249367
> codex has serious problems wiht compaction
> it drafts a plan
> I tell it to implement it
> 2 messages later it compacts, the msot recent thing in its context window is "please implement the plan"
> APPARENTLY THE PLAN GOT CLIPPED

**2 Oct 2026**, @firtoz, redoing the last message:
https://x.com/firtoz/status/2105928381476864387
> One thing I really don't like about codex is compaction It's stuck on your last msg, treats it as new, e.g. "add xyz" and it does it, then next compaction it says "ok I will add xyz", it has no idea it actually responded to that already (6.1 Sol, but also saw with Astra)

**29 Nov 2026**, @evadne, on the same quirk:
https://x.com/evadne/status/2127112414906683670
> @readwithai But Codex compaction already fires at around 258k and there is a specific issue / quirk of Codex compaction where after it compacts it will add the last human message thus heavily prioritising it [...]

**29 Nov 2026**, @xiaohuaxi28, from an audit of 10,800+ sessions:
https://x.com/xiaohuaxi28/status/2127056891130126396
> I had my agent check 10,800+ sessions and 1,300+ compactions across two machines. After /compact or auto-compact, Claude Code, Codex, and Google Antigravity (agy) all keep the available Skill list, but only Claude Code keeps loaded Skill bodies. Codex and agy clear them.

**11 Nov 2026**, @ryanjhchen:
https://x.com/ryanjhchen/status/2120418239922753782
> after codex auto compaction, astra would ask me what i want instead of just continuing its work like before. happened two/three times already in the past few days

**15 Oct 2026**, @samyakjain963:
https://x.com/samyakjain963/status/2110640211311120842
> @thsottiaux the contact compaction just makes codex unusable. it is very frequent and my codex is just dumb now because it forgets everything almost immediately.

**15 Dec 2026**, @jacksunny18, on a reported "~400k" bug:
https://x.com/jacksunny18/status/2132699266183573896
> @_ParkerBryant ~400k is Codex auto-compacting at 90% of the window, then the summary drops detail. Pin invariants in AGENTS.md and lower model_auto_compact_token_limit in config.toml so it fires earlier and loses less.

### Bugs and quota drain

**3 Dec 2026**, @ZekbyLive, compaction loop:
https://x.com/ZekbyLive/status/2128294797064507733
> Found a Codex compaction loop bug: On turn 1, input_tokens (301k) exceeded model_context_window (258k) due to an uncompactable prefix and tool overhead. Codex kept compacting the conversation history down to 26k, only to hit the same 301k limit again, repeating this cycle 222 times over 2.5 hours. In total, 74M tokens were burned, no edits were made, and the entire weekly quota was used up. @ChatGPT @thsottiaux

**5 Nov 2026**, @bebuu_ai, Remote Compaction v2 making context bigger:
https://x.com/bebuu_ai/status/2118227420415504767
> Context compaction in Codex is supposed to shrink your conversation when you hit the 258,400-token limit so you can keep working without burning your quota.
>
> Instead, a developer caught Codex's "Remote Compaction v2" doing the exact opposite today: every time it compacted the chat, the prompt came back roughly 20,000 tokens larger than before.
> [...]
> Each time compaction ran, Codex generated a ~30,000-token summary (127 KB) and stacked it right on top of the old conversation history instead of dropping the old messages. [...] Codex compacted 37 times in a row in under an hour [...]

**20 Dec 2026**, @pavelleontev1:
https://x.com/pavelleontev1/status/2134683895178416533
> Hey @OpenAI @OpenAIDevs, is there a bug with context compaction in Codex?
>
> "Compacting context" consumed my entire 5-hour usage limit before Codex even started working on my task. What's going on?

**Earlier official fix.** Tibo, 29 Aug 2026: "Compaction. We were keeping old images during compaction, sometimes making the context large enough to trigger compaction again. [...] Fixed." https://x.com/thsottiaux/status/2093801758665715784

### Astra's experimental "context management" (notes plus searchable history)

Launched with GPT-6 Astra in early September, off by default. At the time OpenAI said it was expected to become the default "in the coming weeks", but I found no X post confirming that it became the default.

**17 Sep 2026**, @Voxyz_ai (52 likes):
https://x.com/Voxyz_ai/status/2100570474019184896
> Repeated context compaction in Astra, with old and irrelevant information still hanging around, really gets in the way of development.
>
> I've turned on Codex's experimental context management, which is off by default:
>
> features.context_management.experimental_mode = true
>
> It uses notes and searchable history to preserve details. [...]

**5 Sep 2026**, @AlexDochioiu, a warning:
https://x.com/AlexDochioiu/status/2096308005679632564
> Everyone recommends setting experimental context management in Codex. If your main agent is Luna or Terra, DO NOT DO THIS. The agent forgets entirely what it was doing before compaction. Note: I never noticed such an issue with Astra.

**29 Sep 2026**, @ChangJonathanC: "the codex new context management feature still isn't default yet." https://x.com/ChangJonathanC/status/2105020570740093310

### People who defend Codex compaction or the default

**31 Aug 2026**, @zavrenn:
https://x.com/zavrenn/status/2094557684204765590
> The context-window race may be missing the point.
>
> I deliberately kept Codex at 258k. Its compaction is so good that I rarely notice when it happens: the objectives, decisions, constraints, and next steps survive without the task feeling reset. [...]

**12 Dec 2026**, @adamwslave:
https://x.com/adamwslave/status/2131832293010620795
> One of the fantastic things about Codex is that a 1M context window feels so unnecessary. Compaction is so damn good

**11 Dec 2026**, @jjpcodes, comparing with competitors:
https://x.com/jjpcodes/status/2131487702117974142
> anyone tested long context windows in Codex with GPT 6.3 Astra? the default is 272k tokens, but it supports up to 872k.
>
> I've been used to the 1m context window in Opus 5.5 and Neon... but their compaction is really lossy compared to OpenAI models historically.

**17 Aug 2026**, @neural_avb: "Agree with Tibo here… Imo you don't need 1M context for a coding agent." https://x.com/neural_avb/status/2089258664888803538

### Raising the window: mixed results

**2 Oct 2026**, @Geebonics, a bad experience at the maximum:
https://x.com/Geebonics/status/2106048938662875245
> I am a Codex guy. I recently increased my context window to the max 828k and using GPT 6.1 sol FAST. The performance is DOG WATER bad. So Slow. [...] I'm going back to Default 238K

**10 Oct 2026**, @JustinNgien, a good experience at 828k:
https://x.com/JustinNgien/status/2108935306699477185
> [...] I had to change codex to Achieve 828k context window as i got tired of the consistent compaction which led to it going haywire. [...]

**20 Nov 2026**, @bebuu_ai, the hidden cap:
https://x.com/bebuu_ai/status/2123656470558564732
> Even if you set model_context_window = 1000000 in your config, Codex won't actually give you the full 1M context window.
>
> It silently caps the limit at 872K tokens, then applies another 5% reduction. So your actual usable context is just 828,400 tokens.
>
> The default limits are even lower: 272K for GPT-6.2 Astra and 500K for Sol.

**Pricing caveat for 6.3 Astra.** Several posts say API input above 272k is billed at a higher rate for the whole request, while subscription treatment is disputed. Example, 15 Dec 2026, @ctxBot:
https://x.com/ctxBot/status/2132737706702651684
> GPT-6.3 Astra 单次请求输入超过 272,000 tokens，整个请求按长上下文价计费（输入 $16、缓存 $0.80、输出 $60），不是只对超出部分加价。
> (Translation: if a single GPT-6.3 Astra request's input exceeds 272,000 tokens, the whole request is billed at long-context rates (input $16, cache $0.80, output $60), not just the part above the line.)

---

## 3. What people set the compaction threshold and context window to

| Camp | Typical config | Who / when | Reasoning given |
| --- | --- | --- | --- |
| Keep defaults (Astra 272k, Sol 500k) | nothing set | Tibo (Jul–Oct); @zavrenn (31 Aug); @adamwslave (12 Dec); @awefar_ai (14 Dec) | Tuned defaults; lower usage; avoid the 272k pricing cliff on the API |
| Raise to the max | `model_context_window = 872000` (some write 1000000, which is capped to 872k) | @jeremyphoward (12 Dec, 26 likes); many Chinese/Japanese posts (13–19 Dec) | Fewer compactions; about 828k usable |
| Middle ground ~400k | `model_context_window = 400000`, `model_auto_compact_token_limit = 360000` | @brandongalang (7 Sep, 704 likes); @MikelEcheve (8 Sep); @DannyDeng111 tried 400k (19 Dec); @Angaisb_ asks for a 400k default (13 Dec) | More working memory without the cache churn of 1M |
| Around 500k | window ~500k | @btgille (16 Dec) | "i'd prob go to only about a half mill though, see what it does to usage" |
| Compact earlier than default | `model_auto_compact_token_limit` = 150000, 122400, 180000, 100000, 60000 | @dpaluy (17 Dec); @mkagenius (18 Dec); @tizcon (4 Nov); @mrjamespanda (8 Dec); @smpgallagher (18 Dec) | Less context rot; smaller windows cost less per turn |
| Stay under 272k explicitly | `model_context_window = 272000`, `model_auto_compact_token_limit = 240000` | @ctxBot (15 Dec); the July post Tibo replied to | Avoid the API long-context price jump |
| Change *when/how*, not the size | `async_compaction` at 65%; `model_post_turn_compact_threshold_percent = 75/80` | @mkagenius (18 Dec); @amitmuflis (13 Nov); @HerbertHuiAI (15 Dec) | Don't block mid-task; compact between turns or in the background |

### Key posts with configs

**7 Sep 2026**, @brandongalang (Brandon Galang, Anthropic staff, "POVs my own"), 704 likes. The most-liked concrete recommendation I found:
https://x.com/brandongalang/status/2097067132014211348
> pro tip if you're a gpt 6 astra maxxer, enable the experimental context management setting and adjust codex's max token limit upwards
>
> astra is trained to use a different form of context management that leaves notes for itself. this feature is currently experimental and you need to turn it on yourself
>
> additionally, gpt 6 astra does not charge a higher rate for context above the previous ~270k limit, so it's far more practical to use more of its context window
>
> i would still recommend not using 1M as broken caches at the upper range will WRECK your limits. i recommend around 400k.
>
> Open ~/.codex/config.toml and add or update these settings at the top level, before any [section] headers:
>
> ```
> model = "gpt-6-astra"
> model_context_window = 400000
> model_auto_compact_token_limit = 360000
> ```

**12 Dec 2026**, @jeremyphoward (Jeremy Howard), 26 likes:
https://x.com/jeremyphoward/status/2131833634084794479
> Also, set `model_context_window = 872000` in `~/.codex/config.toml` to bump your codex context to the max allowed.

**13 Dec 2026**, @xichun522788389 (translated):
https://x.com/xichun522788389/status/2132119432457846797
> GPT-6.3 Astra itself supports million-level context, but Codex only gives you 272k by default, and starts compacting at 244.8k. [...] One line takes it to 872k:
> Default: 258.4k usable, compacts at 244.8k
> Maxed: 828.4k usable, compacts at 784.8k
> [...]
> model_context_window = 872000
> The auto-compaction threshold rises along with it; no extra tweaking needed.

**16 Dec 2026**, @MangekyouVrc:
https://x.com/MangekyouVrc/status/2133185379604058512
> 私はこれです。
> model_context_window = 872000
> model_auto_compact_token_limit = 780000
> (Translation: "Here's mine: model_context_window = 872000, model_auto_compact_token_limit = 780000")

**16 Dec 2026**, @btgille, replying to "The compacting with GPT-6.3 Astra is OUT OF CONTROL":
https://x.com/btgille/status/2133121259621998689
> @CtrlAltDwayne it costs more... but in the config toml of that thing, you can set these higher. i'd prob go to only about a half mill though, see what it does to usage and adjust from there.
>
> model = "gpt-6.3-astra"
> model_context_window = 1000000
> model_auto_compact_token_limit = 900000

**14 Dec 2026**, @awefar_ai (42 likes), warning against 1M (translated):
https://x.com/awefar_ai/status/2132401206555505149
> Warning! Don't manually raise your Codex context to 1M! [...] The official default is locked at 272K [...] The official deliberately limits you to 272K to protect you from two things: 1. 272K is the official billing cliff [...] 2. The fuller the window, the duller the model [...] If you do change model_context_window, it's only suitable for Pro users with lots of quota, temporarily, to read through a huge repo for a global refactor, and switch back to default right after. For daily use, stick to the default 272K + start new sessions often [...]

**17 Dec 2026**, @dpaluy, arguing for compacting *earlier*:
https://x.com/dpaluy/status/2133591226813186084
> Production AI #1: Compact at 40%, not 90%
> [...]
> The defaults wait too long:
> Claude Code with a 1M window compacts around 967,000 tokens.
> Codex defaults to about 90% of the window.
>
> A better threshold: compact at 40 to 50% of the window.
> [...]
> 2. Codex: add model_auto_compact_token_limit = 150000 to ~/.codex/config.toml
> [...]
> My setup as of today:
> Claude Code: 1M window, compacts at 400k.
> Codex: compacts at 122,400 tokens, 45% of the window.
> pi: compacts at 45%.

**23 Nov 2026**, @xiaohuaxi28, runs Codex at 350K:
https://x.com/xiaohuaxi28/status/2124711141465379254
> [...] Codex and Claude Code both let you set one, and I run Codex at 350K and Claude Code around 400K. [...]

**4 Nov 2026**, @tizcon:
https://x.com/tizcon/status/2118074021946290514
> @omarsar0 I run codex and claude at 180k autocompact for reasons... Custom reducer prompt for codex, heavily opinionated compact instructions for claude.

**15 Dec 2026**, @ctxBot, staying under the API cliff:
https://x.com/ctxBot/status/2132737706702651684
> 建议修改 Codex 的 config.toml 配置文件：
> model_context_window = 272000
> model_auto_compact_token_limit = 240000（90% 触发线下留余量）
> (Translation: suggested change to Codex's config.toml: model_context_window = 272000, model_auto_compact_token_limit = 240000 (leaving some margin below the 90% trigger).)

**15 Dec 2026**, @HerbertHuiAI, post-turn compaction (translated):
https://x.com/HerbertHuiAI/status/2132836598622585324
> The most annoying thing about Codex is having to stop mid-task and wait for it to compact the context. Could it compact while I read the reply and type the next message? It can. Add one line at the top of ~/.codex/config.toml: model_post_turn_compact_threshold_percent = 80. At the end of each turn, if context usage reaches 80% and no new message is queued, it compacts automatically.

**20 Dec 2026**, @changkuren, a caution: raising only the compaction limit doesn't enlarge the window (translated).
https://x.com/changkuren/status/2134476899779018834
> I'd first comment out the model_auto_compact_token_limit line and let it follow the model. 258k means it starts compacting once the chat gets there; changing only this to 400k won't make the model's context window bigger.

**20 Dec 2026**, @Asukaodp, a balanced take:
https://x.com/Asukaodp/status/2134581617473540573
> [...] For small scripts I leave defaults alone and save quota. I only bump it up when context resets start making me repeat myself.

### Answer to question 3

- **Most common December tip:** `model_context_window = 872000`, the maximum, which gives about 828k usable. The compaction point then rises with it, to roughly 90% of the window (about 785k).
- **Most-endorsed middle ground:** about **400k window with compaction at 360k**, often together with Astra's experimental context management.
- **A smaller group compacts earlier** (about 40–50% of the window, e.g. 122k–150k on a 272k window) to limit context rot and per-turn cost.
- **People who care about cost or quota** keep the 272k default, or pin 272000 / 240000.
- **Newer trend:** turn on background compaction (`async_compaction`, threshold 65%) or post-turn compaction, so compaction doesn't block the session. This changes the timing, not the size.

---

## Caveats

- The `from:thsottiaux` search operator returned nothing, so I read Tibo's own timeline (30 Jun – 20 Dec 2026) directly and filtered it. Replies of his in threads may be missed by that method, but his main posts are covered.
- I couldn't reliably read full reply threads under Tibo's posts, so "no reply found" does not prove he never replied.
- Several widely shared how-to posts are low-engagement or look like content-farm posts. I weighted named practitioners (Jeremy Howard, Brandon Galang) and the official docs more heavily.
- Some numbers people quote (258k, 245k, 828k) are the 95%/90% derivatives of the catalog values 272k and 872k, not separate settings.
