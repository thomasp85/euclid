test_that("bounding-box matrices name their coordinate columns", {
  names_2d <- c("xmin", "ymin", "xmax", "ymax")
  names_3d <- c("xmin", "ymin", "zmin", "xmax", "ymax", "zmax")

  expect_identical(
    as.matrix(bbox(-1, -2, 3, 4)),
    matrix(c(-1, -2, 3, 4), nrow = 1, dimnames = list(NULL, names_2d))
  )
  expect_identical(
    as.matrix(bbox(-1, -2, -3, 4, 5, 6)),
    matrix(c(-1, -2, -3, 4, 5, 6), nrow = 1, dimnames = list(NULL, names_3d))
  )
  expect_identical(colnames(as.matrix(bbox())), names_2d)
  expect_identical(colnames(as.matrix(bbox(default_dim = 3))), names_3d)
})
