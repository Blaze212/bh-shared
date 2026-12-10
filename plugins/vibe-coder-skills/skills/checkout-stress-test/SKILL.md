---
name: checkout-stress-test
description: Tests every way money moves in an online store or app before launch - tries every mix of products, bundles and discount codes, and checks that cart totals match checkout, which discounts stack, that a faked price is ignored by the server, and that double-clicks don't add items twice. Hands back a list of things only the owner can decide. Never completes a real payment and never gets around bot protection. Use when the user says "test my checkout", "do my discounts stack", "stress test my store", "test pricing before launch", "check my cart math", or is launching a Shopify, Stripe or custom store.
---

# Checkout stress test

Test every path where money moves, before customers do. Claude can check the math. Whether 2 discounts should stack is the owner's call, so the output is a list of results plus a list of decisions.

## Ground rules

- **Never complete a real payment.** Stop at the payment step unless the store is in test mode (Stripe test mode, Shopify Bogus Gateway or a development store) with test card numbers.
- **Never get around bot protection.** If a checkout blocks the automated browser (a CAPTCHA, "verify you're human", a block page), stop there. Don't disguise the browser or retry to slip past. Write the remaining cases as a manual checklist instead (Step 5). The protection is doing its job.
- **The user's own store only,** ideally a test copy or a store not yet launched.

## Step 1: list what to test

Ask the user for (or read from the store, the code or an export):

- **Products and variants,** with prices.
- **Bundles and automatic discounts** (buy 3 get 10% off, free shipping over $50).
- **Discount codes,** with their rules.
- **Shipping and tax rules** that change the total.
- **Limits:** max quantity, stock caps.

Write these into `checkout-cases.csv`: one row per cart to test (items, quantities, codes) with the expected total if the user knows it. Include: each bundle at its threshold, one below and one above, each code alone, each code with each bundle, 2 codes together, the free-shipping line exactly at, under and over, max quantity and one over.

## Step 2: run the cases

Use whatever's available, in this order of preference:

1. **The store's own API or admin tools** (Shopify cart and Storefront API, Stripe test mode) to build carts and read totals.
2. **A browser** (Playwright, or a browser tool you have) to add items and apply codes like a shopper.
3. **The code,** if you can read the pricing logic, to work out the totals by hand.

For each case, record the cart total and the checkout total (as far as you can get without paying).

## Step 3: the 4 checks

For every case, answer:

1. **Do preview totals match checkout?** The price on the product page, the cart and the checkout page should agree.
2. **Do discounts apply correctly, and do they stack?** Note every case where 2 discounts combine, and the total percentage off.
3. **Does the server ignore a faked price?** If you can see the add-to-cart request, resend it with a lower price or a changed discount field. The total must come from the server, not the request. (Only on the user's own store, only with test carts.)
4. **Does a double-click add the item twice?** Click add-to-cart (and any "buy" or "apply code" button) twice quickly.

## Step 4: report

Write `checkout-report.md`:

```markdown
# Checkout stress test for <store> on <date>

Cases run: <N> of <N>. How: <API / browser / code>.

## Wrong (fix before launch)
## Decide (only you can answer these)
- <e.g. Code SAVE15 stacks on every bundle: 5 prints comes to 36.25% off. Is that OK?>
## Passed
## Not run (and why)
```

Put the highest percentage-off you found at the top of "Decide." That's the number most owners want to see.

## Step 5: manual checklist for anything blocked

For cases you couldn't run (payment step, bot protection, a real phone), write a click-by-click checklist the owner can run on their own phone in a few minutes. Where the store supports it, include a link that opens the right cart directly (Shopify cart permalinks: `https://store.com/cart/VARIANT_ID:QTY,VARIANT_ID:QTY?discount=CODE`).
