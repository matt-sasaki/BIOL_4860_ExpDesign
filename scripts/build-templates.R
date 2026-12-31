# Pre-render script (see _quarto.yml: project.pre-render).
#
# 1. Copies every RELEASED student-facing assignment into templates/, verbatim:
#      course_material/weekNN_*/weekNN-assignment.qmd
#      course_material/weekNN_*/weekNN-data-safari.qmd
#      course_material/project/project-0N-*.qmd
#    so students have a plain static file to download that Quarto's render
#    pipeline never treats as a document to render. templates/ is excluded from
#    rendering (see "!templates/*.qmd" in _quarto.yml) and exists solely as
#    downloadable source files. Do not edit files in templates/ -- they are
#    overwritten on every render. Edit the originals in course_material/ instead.
#
# 2. Reads the UNRELEASED list from _quarto.yml (the "!course_material/..." lines
#    under project.render). Unreleased files are not copied, and any stale rendered
#    output for them is removed from the output directory, so nothing unreleased
#    is ever published. Class datasets data/weekNN-*.csv are copied to templates/
#    only for released weeks.

cfg_lines <- readLines("_quarto.yml", warn = FALSE, encoding = "UTF-8")
out_line <- grep("^\\s+output-dir:", cfg_lines, value = TRUE)[1]
out_dir <- if (is.na(out_line)) "_site" else trimws(sub("^\\s+output-dir:", "", out_line))

hidden_lines <- grep("^\\s*-\\s*\"!course_material/(week[0-9]+_|project/)", cfg_lines, value = TRUE)
hidden_patterns <- sub("^\\s*-\\s*\"!(.*)\"\\s*$", "\\1", hidden_lines)
hidden <- unique(unlist(lapply(hidden_patterns, Sys.glob)))

# Remove stale published output for unreleased files and weeks
for (p in hidden_patterns) {
  if (grepl("^course_material/week[0-9]+_", p)) {
    for (d in Sys.glob(dirname(p))) {
      od <- file.path(out_dir, d)
      if (dir.exists(od)) unlink(od, recursive = TRUE)
    }
  }
}
for (f in hidden) {
  stem <- tools::file_path_sans_ext(basename(f))
  stale <- c(
    list.files(file.path(out_dir, dirname(f)), pattern = paste0("^", stem, "(\\.|_files$)"),
               full.names = TRUE),
    file.path(out_dir, "templates", basename(f))
  )
  stale <- stale[file.exists(stale)]
  if (length(stale)) unlink(stale, recursive = TRUE)
}

all_files <- c(
  Sys.glob("course_material/week*/week*-assignment.qmd"),
  Sys.glob("course_material/week*/week*-data-safari.qmd"),
  Sys.glob("course_material/project/project-*.qmd")
)
source_files <- setdiff(all_files, hidden)

dir.create("templates", showWarnings = FALSE)
old_templates <- list.files("templates", pattern = "\\.qmd$", full.names = TRUE)
if (length(old_templates)) file.remove(old_templates)
file.copy(source_files, file.path("templates", basename(source_files)), overwrite = TRUE)

# Class datasets (see scripts/make-class-data.R)
hidden_weeks <- unique(sub("^.*/(week[0-9]+)_.*$", "\\1-", hidden_patterns[grepl("/week[0-9]+_", hidden_patterns)]))
data_files <- list.files("data", pattern = "\\.csv$", full.names = TRUE)
keep <- !vapply(basename(data_files), function(b) any(startsWith(b, hidden_weeks)), logical(1))
old_csv <- list.files("templates", pattern = "\\.csv$", full.names = TRUE)
if (length(old_csv)) file.remove(old_csv)
if (any(keep)) file.copy(data_files[keep], file.path("templates", basename(data_files[keep])), overwrite = TRUE)
for (b in basename(data_files)[!keep]) {
  stale <- file.path(out_dir, "templates", b)
  if (file.exists(stale)) unlink(stale)
}

cat(sprintf("build-templates.R: copied %d assignment file(s) into templates/ (%d unreleased, hidden)\n",
            length(source_files), length(setdiff(all_files, source_files))))
