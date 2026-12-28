# Generates SIMULATED placeholder datasets for the class-collected activities.
# Each file has the same columns the class will record. When you collect real
# data, export a CSV with the same column names and overwrite the file in data/.
# Files are copied to templates/ (and published) only for released weeks, see
# scripts/build-templates.R. Run:  Rscript scripts/make-class-data.R
set.seed(4860)
dir.create("data", showWarnings = FALSE)

# ---- Weeks 4, 6, 9, 10: seeds -------------------------------------------------
varieties <- tibble::tribble(
  ~variety,        ~len, ~wid, ~mass_per_vol,
  "Lentil",         6.5,  6.0, 0.00085,
  "Black bean",    11.0,  6.5, 0.00115,
  "Pinto bean",    12.5,  7.5, 0.00100,
  "Lima bean",     20.0, 12.0, 0.00095
)
n_pairs <- 16
pairs <- data.frame(pair = sprintf("P%02d", 1:n_pairs),
                    variety = rep(varieties$variety, length.out = n_pairs))
seeds <- do.call(rbind, lapply(seq_len(nrow(pairs)), function(i) {
  v <- varieties[varieties$variety == pairs$variety[i], ]
  len <- rlnorm(10, log(v$len), 0.10)
  wid <- v$wid * (len / v$len)^0.8 * rlnorm(10, 0, 0.06)
  thick <- 0.6 * wid * rlnorm(10, 0, 0.06)
  mass <- v$mass_per_vol * len * wid * thick * rlnorm(10, 0, 0.05)
  data.frame(pair = pairs$pair[i], variety = pairs$variety[i],
             seed = 1:10, length_mm = round(len, 1), width_mm = round(wid, 1),
             mass_g = round(mass, 2),
             color = sample(c("light", "medium", "dark"), 10, TRUE,
                            prob = switch(pairs$variety[i],
                              "Lentil" = c(.3, .5, .2), "Black bean" = c(0, .05, .95),
                              "Pinto bean" = c(.5, .5, 0), c(.9, .1, 0))))
}))
seeds$mass_g[seeds$pair == "P03" & seeds$seed == 4] <- 0.03   # damaged seed (outlier)
write.csv(seeds, "data/week04-seeds.csv", row.names = FALSE)

# ---- Week 4: class survey ------------------------------------------------------
n <- 28
height <- rnorm(n, 170, 9)
survey <- data.frame(
  student = sprintf("S%02d", 1:n),
  height_cm = round(height, 1),
  arm_span_cm = round(height + rnorm(n, 1.5, 3.5), 1),
  handspan_cm = round(0.115 * height + rnorm(n, 0, 1.0), 1),
  pulse_bpm = round(rnorm(n, 72, 9)),
  handedness = sample(c("right", "left"), n, TRUE, prob = c(.9, .1)),
  commute_min = round(rlnorm(n, log(15), 0.8)),
  sleep_h = round(rnorm(n, 7, 1), 1)
)
write.csv(survey, "data/week04-class-survey.csv", row.names = FALSE)

# ---- Week 5: guess the mass (Galton-style) -------------------------------------
true_mass <- 2150  # g; replace with your object's actual mass
guess <- round(true_mass * rlnorm(n, log(0.95), 0.35), -1)
guess[sample(n, 1)] <- 9000   # one wild guess
write.csv(data.frame(guesser = sprintf("S%02d", 1:n), guess_g = guess,
                     true_mass_g = true_mass),
          "data/week05-mass-guesses.csv", row.names = FALSE)

# ---- Week 6: seed batches ------------------------------------------------------
batches <- do.call(rbind, lapply(1:8, function(g)
  do.call(rbind, lapply(1:10, function(b)
    data.frame(team = paste0("T", g), batch = b, seed = 1:5,
               mass_g = round(rnorm(5, 0.38, 0.07), 2))))))
write.csv(batches, "data/week06-seed-batches.csv", row.names = FALSE)

# ---- Weeks 11-13: radish dishes ------------------------------------------------
combos <- expand.grid(salt_pct = c(0, 0.5, 1, 2), light = c("Light", "Dark"),
                      stringsAsFactors = FALSE)
dishes <- do.call(rbind, lapply(1:8, function(g) {
  idx <- ((g + 2 * (0:3)) %% 8) + 1        # each group gets 4 of the 8 combinations
  cbind(team = paste0("T", g), combos[idx, ])
}))
dishes$dish <- sprintf("D%02d", seq_len(nrow(dishes)))
grp_eff <- setNames(rnorm(8, 0, 1.5), paste0("T", 1:8))
dish_eff <- rnorm(nrow(dishes), 0, 2)
dishes$n_seeds <- 10
p <- plogis(3 - 1.8 * dishes$salt_pct + ifelse(dishes$light == "Dark", 0.3, 0))
dishes$n_germinated <- rbinom(nrow(dishes), 10, p)
base <- ifelse(dishes$light == "Dark", 30 - 8 * dishes$salt_pct, 26 - 4.5 * dishes$salt_pct)
seedlings <- do.call(rbind, lapply(seq_len(nrow(dishes)), function(i) {
  k <- dishes$n_germinated[i]
  if (k == 0) return(NULL)
  data.frame(dish = dishes$dish[i], team = dishes$team[i],
             salt_pct = dishes$salt_pct[i], light = dishes$light[i],
             seedling = seq_len(k),
             radicle_mm = round(pmax(2, base[i] + grp_eff[dishes$team[i]] + dish_eff[i] +
                                       rnorm(k, 0, 4)), 1))
}))
dishes <- dishes[, c("dish", "team", "salt_pct", "light", "n_seeds", "n_germinated")]
write.csv(dishes, "data/week11-radish-dishes.csv", row.names = FALSE)
write.csv(seedlings, "data/week11-radish-seedlings.csv", row.names = FALSE)
cat("wrote", length(list.files("data")), "files to data/\n")

# ---- Week 3: seed sampling bias ------------------------------------------------
true_len <- 12
samp <- do.call(rbind, lapply(sprintf("P%02d", 1:16), function(pr) rbind(
  data.frame(pair = pr, method = "Hand-picked", seed = 1:10,
             length_mm = round(rnorm(10, true_len * 1.10, 1.8), 1)),
  data.frame(pair = pr, method = "Random", seed = 1:10,
             length_mm = round(rnorm(10, true_len, 2.2), 1)))))
write.csv(samp, "data/week03-seed-sampling.csv", row.names = FALSE)
write.csv(data.frame(true_mean_length_mm = true_len), "data/week03-seed-truth.csv", row.names = FALSE)
