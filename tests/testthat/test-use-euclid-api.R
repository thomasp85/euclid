test_that("the Euclid API can be configured in another package", {
  skip_if_not_installed("usethis")
  skip_if_not_installed("roxygen2")
  path <- tempfile()
  on.exit(unlink(path, recursive = TRUE))
  usethis::create_package(path, fields = list(Package = "euclidApiTest"), open = FALSE)

  use_euclid_api(path)
  files <- c("DESCRIPTION", "NAMESPACE", "src/Makevars", "R/euclid-api-import.R")
  files <- file.path(path, files)
  description <- read.dcf(files[1])
  linking_to <- trimws(strsplit(description[1, "LinkingTo"], ",")[[1]])
  expect_setequal(sub(" *[(].*$", "", linking_to), c("BH", "cgalh", "cpp11", "euclid"))
  expect_match(description[1, "Imports"], "euclid", fixed = TRUE)
  expect_match(description[1, "Remotes"], "dickoa/cgalh", fixed = TRUE)
  expect_match(description[1, "Remotes"], "thomasp85/euclid", fixed = TRUE)
  expect_true("importFrom(euclid,geometry_type)" %in% readLines(files[2]))
  expect_true("PKG_LIBS = -lmpfr -lgmp" %in% readLines(files[3]))

  initial <- tools::md5sum(files)
  use_euclid_api(path)
  expect_identical(tools::md5sum(files), initial)

  writeLines("PKG_CPPFLAGS = -Icustom", files[3])
  use_euclid_api(path)
  expect_identical(readLines(files[3]), "PKG_CPPFLAGS = -Icustom")

  configure_template <- file.path(path, "src", "Makevars.in")
  file.rename(files[3], configure_template)
  use_euclid_api(path)
  expect_false(file.exists(files[3]))
  expect_identical(readLines(configure_template), "PKG_CPPFLAGS = -Icustom")
})

test_that("existing C++ source and manual namespace are preserved", {
  skip_if_not_installed("usethis")
  skip_if_not_installed("roxygen2")
  path <- tempfile()
  on.exit(unlink(path, recursive = TRUE))
  usethis::create_package(path, fields = list(Package = "euclidApiTest"), open = FALSE)
  dir.create(file.path(path, "src"))
  cpp <- file.path(path, "src", "existing.cpp")
  writeLines('#include <euclid.h>', cpp)
  namespace <- file.path(path, "NAMESPACE")
  writeLines("export(my_function)", namespace)

  use_euclid_api(path)
  expect_identical(
    readLines(namespace),
    c("export(my_function)", "importFrom(euclid,geometry_type)")
  )
  expect_identical(readLines(cpp), '#include <euclid.h>')
  expect_false(file.exists(file.path(path, "R", "euclid-api-import.R")))
})
