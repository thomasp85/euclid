test_that("line-coordinate lookups use exact arithmetic", {
  diagonal <- line(2, -3, 1)
  expect_s3_class(y_at_x(diagonal, 0), "euclid_exact_numeric")
  expect_true(y_at_x(diagonal, 0) * 3 == 1)
  expect_true(x_at_y(diagonal, exact_numeric(1) / 3) == 0)

  x <- exact_numeric(c(0, 1, 2)) / 3
  expect_true(all(x_at_y(diagonal, y_at_x(diagonal, x)) == x))
  expect_true(all(y_at_x(line(c(1, 2), -1, 0), c(1, 2, 3)) == c(1, 4, 3)))
})

test_that("undefined and missing coordinates return exact NA", {
  lines <- line(c(0, 1, 2, 0, NA), c(1, 0, 3, 0, 1), c(-2, -3, -1, 0, 1))
  expect_equal(as.numeric(x_at_y(lines, 0)), c(NA, 3, 0.5, NA, NA))
  expect_equal(as.numeric(y_at_x(lines, 0)), c(2, NA, 1 / 3, NA, NA))
  expect_true(is.na(y_at_x(lines[1], NA_real_)))
  expect_length(x_at_y(line(), 0), 0)
  expect_length(y_at_x(lines, numeric()), 0)
})

test_that("line-coordinate lookups require planar lines", {
  expect_error(x_at_y(line(default_dim = 3), 1), "2D")
  expect_error(y_at_x(point(0, 0), 1), "2D")
})
