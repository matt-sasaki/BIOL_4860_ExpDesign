# In-class data collection: plan, supplies, and data files

Not published with the site (`.md` files outside the render list are not rendered). Placeholder CSVs in `data/` are **simulated**. After each activity, export the class data to a CSV with the *same column names* and overwrite the matching file in `data/`.

| Wk | In-class activity | Supplies | Data file (columns) | Used in |
|----|----|----|----|----|
| 2 | Hypotheses from spurious correlations | Projector | none | Week 2 slides |
| 3 | Sketch a design; sampling bias with seeds | \~100 mixed dried seeds per pair, 10×10 paper grid, rulers or calipers, dice | `week03-seed-sampling.csv` (pair, method, seed, length_mm); `week03-seed-truth.csv` (true mean, measured by you) | W3 tutorial |
| 4 | Anscombe; build class dataset | 10 seeds of one variety per pair (lentil, black bean, pinto, lima), kitchen scale (0.01 g if possible), calipers/rulers, shared sheet | `week04-seeds.csv` (pair, variety, seed, length_mm, width_mm, mass_g, color); `week04-class-survey.csv` | W4, 5, 6, 9, 10, 11 |
| 5 | Guess the mass | One mystery object (you choose; weigh it beforehand) | `week05-mass-guesses.csv` (guesser, guess_g, true_mass_g) | W5 tutorial |
| 6 | Seeds in batches | Scale, one bag of a single seed type | `week06-seed-batches.csv` (team, batch, seed, mass_g) | W6 tutorial |
| 7 | none (more lecture time) | none | `palmerpenguins` package | W7 tutorial and PS |
| 9 | Size scaling | none (reuse Week 4 data) | Week 4 files | W9 |
| 10 | Match the test to the model | Printed cards | none | W10 slides |
| 11 | Radish experiment setup | 64 petri dishes or shallow containers with lids (or zip bags), filter paper/paper towels, \~320 radish seeds, salt, 4 solutions (0, 0.5, 1, 2 % w/v), graduated cylinder, a dark box, a windowsill/lamp, rulers | `week11-radish-dishes.csv` (dish, team, salt_pct, light, n_seeds, n_germinated); `week11-radish-seedlings.csv` (dish, team, salt_pct, light, seedling, radicle_mm) | W11–14 |
| 12 | Generate the distributions (coins, counts) | Coins | none | W12 slides |
| 13 | Spot the structure | Printed methods paragraphs | none (tutorial reuses radish data) | W13 |
| 14 | Shuffle the labels (real radish data) | Index cards, markers | Week 11 radish files | W14 |

## Radish design (Week 11)

- 8 treatment combinations: salt 0, 0.5, 1, 2 % × light/dark. 8 teams; each team draws **4 of the 8** (the generator uses a balanced incomplete scheme so each combination appears 4 times).
- Dish = experimental unit (10 seeds per dish). Teams are a random effect in Week 13.
- Measure Wednesday (about 2 days): number germinated, root length of each germinated seedling (mm).
- **Pilot it before the semester.** Radish germination is usually very high. If 0–1 % salt gives \~100 % and 2 % still gives \~100 %, raise the top concentrations (e.g. 0, 1, 2, 3 %). The simulated data assume germination falls to roughly 35–45 % at 2 % salt.
- Keep dishes warm (about 20–25 °C), moist but not flooded, and avoid setting up before a break (mold).

## Practical notes

- Use anonymous IDs and make survey items optional.
- Invertebrates (e.g., mealworms) were discussed as an option, but are not used in this plan.
- Class-data file names must stay the same so tutorials and problem sets keep working.
