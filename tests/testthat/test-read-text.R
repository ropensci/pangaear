test_that("long descriptions leave the column names and first row intact", {
  path <- tempfile(fileext = ".txt")
  for (end in c(999, 1000, 1001, 2134)) {
    writeLines(c(
      "/* DATA DESCRIPTION:",
      "Citation:\tExample",
      rep("\tcontinued", end - 4),
      "Size:\t4 data points",
      "*/",
      "Event\tDepth [m]",
      "A\t1",
      "B\t2"
    ), path)

    expect_equal(read_meta(path)$size, "4 data points")
    data <- read_csv(path)
    expect_named(data, c("Event", "Depth [m]"))
    expect_equal(data$Event, c("A", "B"))
    expect_equal(data[[2]], 1:2)
  }
})

test_that("incomplete descriptions fail at the end of the file", {
  path <- tempfile(fileext = ".txt")
  writeLines(c("/* DATA DESCRIPTION:", "Citation:\tExample"), path)
  expect_error(read_meta(path), "end of the data description")
  writeLines(c("/* DATA DESCRIPTION:", "*/"), path)
  expect_error(read_csv(path), "column names")
})
