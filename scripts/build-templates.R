# Pre-render script (see _quarto.yml: project.pre-render).
#
# 1. Copies every RELEASED assignment/Data Safari/project .qmd file into
#    templates/, verbatim, so students have a plain static file to download that
#    Quarto's render pipeline never treats as a document to render. The copies in
#    templates/ are excluded from rendering (see "!templates/*.qmd" in
#    _quarto.yml) and exist solely as downloadable source files.
#
# 2. Reads the UNRELEASED list from _quarto.yml (the "!lectures/..." and
#    "!assignments/..." lines under project.render). Files matching those lines
#    are not copied to templates/, and any stale rendered output for them is
#    removed from the output directory, so nothing unreleased is ever published.
#
# Do not edit files in templates/ directly -- they are overwritten on every
# render. Edit the originals in assignments/ instead.

# Read _quarto.yml as plain text (no YAML parser needed): the unreleased list is
# every  - "!lectures/..."  or  - "!assignments/..."  line under project.render.
cfg_lines <- readLines("_quarto.yml", warn = FALSE, encoding = "UTF-8")
out_line <- grep("^\\s+output-dir:", cfg_lines, value = TRUE)[1]
out_dir <- if (is.na(out_line)) "_site" else trimws(sub("^\\s+output-dir:", "", out_line))

hidden_lines <- grep("^\\s*-\\s*\"!(lectures|assignments)/", cfg_lines, value = TRUE)
hidden_patterns <- sub("^\\s*-\\s*\"!(.*)\"\\s*$", "\\1", hidden_lines)
hidden <- unique(unlist(lapply(hidden_patterns, Sys.glob)))

# Remove stale published output for unreleased files
for (f in hidden) {
  stem <- tools::file_path_sans_ext(basename(f))
  dir <- dirname(f)
  stale <- c(
    list.files(file.path(out_dir, dir), pattern = paste0("^", stem, "(\\.|_files$)"),
               full.names = TRUE),
    file.path(out_dir, "templates", basename(f))
  )
  stale <- stale[file.exists(stale)]
  if (length(stale)) unlink(stale, recursive = TRUE)
}

all_files <- list.files("assignments", pattern = "\\.qmd$", full.names = TRUE)
source_files <- setdiff(all_files, hidden)

dir.create("templates", showWarnings = FALSE)

# Clear out any stale templates from files that were renamed/removed/hidden
old_templates <- list.files("templates", pattern = "\\.qmd$", full.names = TRUE)
file.remove(old_templates)

file.copy(source_files, file.path("templates", basename(source_files)), overwrite = TRUE)

# Class datasets: data/weekNN-*.csv are copied next to the templates (as
# templates/weekNN-*.csv) only for RELEASED weeks, so tutorials can link to them.
# Edit/replace the originals in data/ (see scripts/make-class-data.R).
hidden_prefixes <- unique(sub("^.*/(week[0-9]+-).*$", "\\1", hidden_patterns[grepl("/week[0-9]+-", hidden_patterns)]))
data_files <- list.files("data", pattern = "\\.csv$", full.names = TRUE)
keep <- !vapply(basename(data_files), function(b) any(startsWith(b, hidden_prefixes)), logical(1))
old_csv <- list.files("templates", pattern = "\\.csv$", full.names = TRUE)
if (length(old_csv)) file.remove(old_csv)
if (any(keep)) file.copy(data_files[keep], file.path("templates", basename(data_files[keep])), overwrite = TRUE)
for (b in basename(data_files)[!keep]) {
  stale <- file.path(out_dir, "templates", b)
  if (file.exists(stale)) unlink(stale)
}

cat(sprintf("build-templates.R: copied %d assignment file(s) into templates/ (%d unreleased, hidden)\n",
            length(source_files), length(setdiff(all_files, source_files))))
