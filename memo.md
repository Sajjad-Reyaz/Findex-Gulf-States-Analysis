# Who holds an account but does not use it, and why

Mohamed Sajjad Reyaz | Data: World Bank Global Findex 2025

## Why look at this

Opening a bank account is not free for anyone involved. The customer goes through onboarding and identity checks, and the bank carries the compliance cost, the account infrastructure, and the payment rails that sit behind it. All of that is fixed cost, paid whether the account gets used or not. An account that is opened and then left dormant for payments earns nothing back on any of it.

So the interesting question is not how many people in the Gulf have accounts. On that measure the region already does well. The question is how many have one and still do not pay with it, and whether that group is shrinking evenly or staying concentrated somewhere specific.

Findex splits every country into demographic subgroups, which makes it possible to ask the second half of that question rather than only the first.

## What the data covers

Saudi Arabia, the UAE, Bahrain and Kuwait, across the 2014, 2017 and 2021 survey waves. Bahrain and Kuwait were not surveyed on the payment indicator in 2021, so their most recent wave is 2017. Qatar and Oman had no usable coverage and are excluded.

The payment measure is `g20.made`, which counts any digital payment made from an account, including bill payments. The narrower in-store purchase indicator only exists for 2024 and only for two countries, so it could not be used. This matters for reading the figures below: because the measure is broad, the gaps reported here understate how much day to day retail spending is still cash.

Two gap measures are used throughout. One is in percentage points of all adults, which sizes the segment. The other is the share of account holders who are not paying digitally, which is the one used for comparing subgroups, since it holds account ownership constant.

## Method, and why the subgroup sizes had to be recovered

The headline numbers are straightforward subtraction. The subgroup analysis was harder, because Findex reports each subgroup's rate but never how large that subgroup is. The population column is identical on every row of a country and year.

The national figure, though, is the weighted average of the two halves of any split, so the weight can be solved for algebraically. This was done twice, once from account ownership and once from digital payments, giving two independent estimates of the same quantity as a cross-check.

Two things confirm this works. First, the income split is defined as the poorest 40 per cent, so the method has a known answer to hit on those rows. It returns between 0.395 and 0.430 across all ten country and year combinations. Second, the recovered share is fitted to account ownership but was then applied to gaps, which it was never fitted to. It reproduces the reported national gap exactly on eight of ten splits, and misses by 0.61 percentage points at worst, on Saudi education, against a gap of 23.9 points.

Those shares then made it possible to separate two things that look identical in the national figures: whether a country improved because people changed behaviour, or because the population shifted towards groups that were already doing better. Freezing one and moving the other isolates each. Running both at once and taking the residual gives the interaction, which turned out to be negligible everywhere, meaning the two effects can be reported separately without much loss.

## What the data shows

Saudi Arabia converged hard. The national gap fell from 23.9 points in 2014 to 2.6 in 2021, and almost every subgroup landed within two to three points of each other. Women went from 29.3 to 2.9. The poorest 40 per cent went from 28.7 to 2.9.

One subgroup did not follow. Adults with primary education or less were still at 16.5 points. In the UAE the same subgroup moved the wrong way entirely, from 14.4 points in 2014 up to 19.4 in 2021, while every other group improved.

Measured as a share of account holders, the pattern is clearer still. Of Kuwaiti account holders with primary education or less, 63.5 per cent were not making digital payments. In Saudi Arabia the figure is 21.5 per cent, in the UAE 25.5 per cent, against national averages of 3.5 and 12.8 per cent respectively.

The obvious explanation is that this is really about income and infrastructure rather than education. People with less schooling tend to earn less, live in less developed areas, and shop where cash is the only option, which would make this a supply side problem about merchant acceptance rather than anything to do with the individual.

The income comparison argues against that. Comparing the two subgroups directly, in the latest wave available:

| | Primary education or less | Poorest 40 per cent | Difference |
|---|---|---|---|
| Kuwait (2017) | 63.5% | 26.6% | 37.0 points |
| Saudi Arabia (2021) | 21.5% | 4.4% | 17.1 points |
| UAE (2021) | 25.5% | 13.5% | 12.0 points |
| Bahrain (2017) | 27.6% | 24.2% | 3.4 points |

Most people with primary education or less are also in the poorest 40 per cent, so these two groups overlap heavily. If low income and poor merchant coverage were doing the work, the two rows should look similar. In three of four countries they do not. Low income adults are paying digitally at rates far closer to the national average, while the low education group stays stuck. Whatever is holding that group back does not appear to be simply that the shops around them only take cash.

Bahrain is the exception, and worth stating plainly rather than working around. Its two figures are 3.4 points apart, which is close to no difference at all. Bahrain's education subgroup converges in a way the others do not. That may be measurement noise, since Bahrain's most recent wave is 2017 and its share estimates were the least stable in the dataset. But it may also be that Bahrain is doing something the others are not, and that is worth looking into rather than smoothing over.

## What this suggests

Technological literacy sounds like a dated concern. The data suggests it is not. Across every country here, and most starkly in Kuwait, the people least likely to use an account they already hold are the people with the least formal education, and this holds even after income is accounted for.

Chart 1 shows this most directly. In three of four countries the education bar stands well clear of everything else. Bahrain, again, is the exception.

Banks are not in a position to fix anyone's schooling. But the gap here does not look like it needs a degree to close. It looks like a familiarity problem, where the system feels foreign rather than being genuinely out of reach.

That points at something quite small and quite cheap. A short walkthrough at the point of account opening, showing what the app or the portal actually does, would address the specific barrier the data points at. Doing it on a laptop or desktop rather than a phone would matter, since a customer without a smartphone can still use a shared or workplace machine, and demonstrating on a phone quietly excludes exactly the people the intervention is for.

The wider point for anyone building payment products in this region is that the remaining growth is not in opening more accounts. Account ownership is already high. It is in the segment that has an account and does not use it, and that segment is defined by education rather than by income or gender.

## Limitations

Four countries, and two of them have no data after 2017. This is not the GCC, and should not be described as such. Qatar and Oman are missing entirely.

These are countries with very large migrant populations, and Findex does not record nationality or migration status. Education is being used as a proxy here, and it is quite possible that the real divide is between citizens and expatriate workers, with education standing in for something it only partly captures. That cannot be tested with this data.

The supply side argument is weakened above but not closed off. Findex only records what people did, not what was available to them. Properly separating the two would need something like the density of merchants accepting card payments, particularly around labour accommodation and industrial areas. That figure does not exist in this dataset, and its absence is the biggest single gap in the argument.

There are no sample sizes or standard errors published in the country level file, so none of the differences above can be called statistically significant, and small differences between subgroups should not be read too closely.

One further observation worth recording. The decomposition showed the change over time to be almost entirely behavioural, with population composition contributing very little. Gender in particular contributed almost nothing to the change in any country. Whatever is driving the remaining gap, it is not that the male and female composition of these populations is shifting, and framing this as primarily a gender access problem would not be supported by the data.
