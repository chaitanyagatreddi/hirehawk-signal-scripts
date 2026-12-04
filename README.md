# HireHawk signal scripts

Scripts used in the HireHawk Marketing Manager take-home (Texas personal injury firms, 5 to 30 people). Each one calls a data endpoint through the [Monid](https://monid.ai) command-line tool and runs several firms at a time. Results were read by hand before anything went into the sheet. Nobody was contacted.

| Folder | What it does | Monid endpoint |
|---|---|---|
| `maps/` | Finds each firm on Google Maps, then pulls its 20 newest reviews. Recent 1 or 2 star reviews about no callbacks or no case updates count as a signal. | Litescrape `/google/maps`, `/google/reviews` |
| `trustpilot/` | Pulls the 20 newest Trustpilot reviews by firm domain. | DataForSEO `/trustpilot/reviews` |
| `googlejobs/` | Last pass for firms with no signal: searches Google Jobs by exact firm name. A post counts only if the employer is the same firm and the role is intake, case manager, paralegal, legal assistant, receptionist or client coordinator. | Litescrape `/google/jobs` |
| `emails/` | Finds the decision maker's work email, then checks it can receive mail. Only "valid" emails on the firm's own domain were used. | outbound.dev `/people/enrich/email`, `/emails/verify` |

## Run

1. Install the Monid CLI and add a key: `monid keys add --key <key> --label main`
2. Run a folder's script, e.g. `./maps/run.sh`. Results are written to that folder's `out/` (not in this repo).

## Inputs

- `maps/firms.tsv`: sheet row, firm name, city
- `trustpilot/tp.tsv`: sheet row, firm domain
- `googlejobs/gjobs.tsv`: sheet row, firm name
- `emails/people.tsv`: sheet row, decision maker, firm domain

Full loops and prompts: https://docs.google.com/document/d/16ZRH0PYkfBNFAJ75BpcYubVunEhPH4XCOAdJc0Ml91U/edit
