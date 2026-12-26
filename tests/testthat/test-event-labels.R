context("event labels")

event_metadata <- function(events) {
  path <- tempfile(fileext = ".txt")
  on.exit(unlink(path))
  writeLines(c("/* DATA DESCRIPTION:", paste0("Event(s):\t", events[1]),
               if (length(events) > 1) paste0("\t", events[-1]),
               "Size:\t1 data point", "*/", "Value", "1"), path)
  read_meta(path)
}

test_that("single events keep their alternate labels", {
  meta <- event_metadata("Dome_Fuji (DF) * LATITUDE: -77.316670")
  expect_identical(meta$event_labels, "Dome_Fuji (DF)")
  expect_identical(meta$events$LATITUDE, "-77.316670")
  expect_identical(event_metadata(
    "EDC (Dome C) (URI: https://example.org) * LATITUDE: -75.1"
  )$event_labels, "EDC (Dome C)")
})

test_that("wrapped comments are not extra events", {
  lines <- c("Vostok * LATITUDE: -78.46 * COMMENT: accumulation between 2.2 and",
             "22.5 g/cm**2/yr, about 250 ka")
  meta <- event_metadata(lines)
  expect_identical(meta$event_labels, "Vostok")
  expect_identical(meta$events, paste(lines, collapse = "; "))
})

test_that("event labels follow header order, even with semicolons in comments", {
  lines <- c("177-1089B * LATITUDE: -40.9 * COMMENT: 26 cores; 246 m recovered",
             "177-1089A * DATE/TIME: 1997-12-19T16:15:00")
  meta <- event_metadata(lines)
  expect_identical(meta$event_labels, c("177-1089B", "177-1089A"))
  expect_identical(meta$events, paste(lines, collapse = "; "))
})

test_that("labels are only added for event metadata", {
  expect_identical(event_metadata("Station 1")$event_labels, "Station 1")
  path <- tempfile(fileext = ".txt")
  on.exit(unlink(path))
  writeLines(c("/* DATA DESCRIPTION:", "Size:\t1 data point", "*/",
               "Value", "1"), path)
  expect_identical(read_meta(path), list(size = "1 data point"))
})
