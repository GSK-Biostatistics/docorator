#'  Construct document header
#'
#'  Define document header through a series of `fancyrow`s. Each row represents
#'  a new line in the header with options for positioning text at left, center,
#'  and/or right positions.
#'
#' @param ... Series of objects of class `fancyrow`. Each entry represents a new
#'   row in the document header.
#'
#' @return Character string containing latex code for the `fancyhead` entries as
#'   part of the `fancyhdr` latex framework
#'
#' @export
#' @examples
#' fancyhead(
#'  fancyrow(left = "Protocol: 12345", right = doc_pagenum()),
#'  fancyrow(center = "Demographic Summary")
#' )
#'
fancyhead <- function(...) {
  dots <- list(...)
  if (rlang::is_empty(dots)) {
    return(NULL)
  }
  check_fancyrows(dots)

  structure(
    dots,
    class = c("fancyhead", "fancyhdr")
  )
}

#'  Construct document footer
#'
#'  Define document footer through a series of `fancyrow`s. Each row represents
#'  a new line in the footer with options for positioning text at left, center,
#'  and/or right positions.
#'
#' @param ... Series of objects of class `fancyrow`. Each entry represents a new
#'   row in the document footer.
#'
#' @return Character string containing latex code for the `fancyfoot` entries as
#'   part of the `fancyhdr` latex framework
#'
#' @export
#' @examples
#' fancyfoot(
#'  fancyrow(left = "My first footnote", right = doc_datetime())
#' )
#'
fancyfoot <- function(...) {
  dots <- list(...)
  if (rlang::is_empty(dots)) {
    return(NULL)
  }
  check_fancyrows(dots)

  structure(
    dots,
    class = c("fancyfoot", "fancyhdr")
  )
}

#'  Construct document header row
#'
#'  Define a single row in the document header/footer. Each row represents
#'  a single line of text, with options for positioning text at left, center,
#'  and/or right.
#'
#' @param left Character string to be aligned to the left side of the row.
#' @param center Character string to be aligned to the center of the row.
#' @param right Character string to be aligned to the right side of the row.
#'
#' @return Object of class `fancyrow`
#' @export
#' @examples
#' fancyrow(left = "Left most text", right = "Right most text")
#'
#' fancyrow(center = "Just text in the center")
#'
#' fancyrow(left = "All", center = "Three", right = "Positions filled")
fancyrow <- function(left = NA, center = NA, right = NA) {
  # Check that all arguments are single strings
  check_fancyrow_string(left = left, center = center, right = right)

  structure(
    list(left = left, center = center, right = right),
    class = "fancyrow"
  )
}

#' Check that all arguments in fancyrow() are single strings or NA
#' @param left Character string to be aligned to the left side of the row.
#' @param center Character string to be aligned to the center of the row.
#' @param right Character string to be aligned to the right side of the row.
#' @noRd
#' @keywords internal
#'
check_fancyrow_string <- function(left = NA, center = NA, right = NA) {
  # Create list of arguments for iteration
  args <- list(left = left, center = center, right = right)
  errors <- character(0)

  for (name in names(args)) {
    value <- args[[name]]
    # Check if arguments are a vector of size greater than 1
    if (length(value) > 1) {
      errors <- c(
        errors,
        cli::format_message(
          "{.arg {name}} must be a single value, but has a length of {length(value)}."
        )
      )
      next
    }

    # Check if arguments contain any non-string values if not NA
    if (!is.na(value) && !is.character(value)) {
      errors <- c(
        errors,
        cli::format_message(
          "{.arg {name}} must be a character string or NA, but is {class(value)}."
        )
      )
    }
  }

  if (length(errors) > 0) {
    cli::cli_abort(c("Invalid input in fancyrow():", errors))
  }

  invisible(TRUE)
}

#' Check that header and footer args are of class `fancyhdr`
#' @param x object passed to `as_docorator`
#' @param chr_ok Whether to accept character vectors as input
#' @noRd
#'
check_fancyhdr <- function(x, chr_ok = FALSE) {
  if (rlang::is_empty(x)) {
    return(invisible(x))
  }

  class_ok <- "fancyhdr"
  if (chr_ok) {
    class_ok <- c("fancyhdr", "character")
  }

  if (!inherits(x, class_ok)) {
    cli::cli_abort(
      "The {.arg {rlang::caller_arg(x)}} argument must be class {.cls {class_ok}} or empty, not {.obj_type_friendly {x}}.",
      call = rlang::caller_env()
    )
  }
  invisible(x)
}

#' Check that all entries are class `fancyrow`
#'
#' @param x List of entries passed to `fancyheader` or `fancyfooter`
#'
#' @noRd
check_fancyrows <- function(x) {
  for (idx in seq_along(x)) {
    if (!inherits(x[[idx]], "fancyrow")) {
      cli::cli_abort(
        "Entry number {idx} is not an object of class `fancyrow`.",
        call = rlang::caller_env()
      )
    }
  }
}

#' Convert `fancyrow` to tibble
#'
#' @param x Object of class `fancyrow`
#'
#' @return tibble
#' @noRd
as_tibble_fancyrow <- function(x, ...) {
  dplyr::tibble(left = x$left, center = x$center, right = x$right)
}

#' Process headers/footers
#'
#' @param x header or footer
#' @param escape_latex Boolean to escape latex in header/footer
#' @param engine render engine to dictate how the headers and footers should be constructed
#'
#' @return character string containing headers and footers latex code
#' @export
#' @keywords internal
#'
#' @examples
#' header <- fancyhead(
#' fancyrow(left = "Protocol: 12345", right = doc_pagenum()),
#' fancyrow(center = "Demographic Summary"))
#'
#' hf_process(header)
#'
hf_process <- function(x, escape_latex = TRUE, fontsize = 10, engine = "latex") {
  engine <- match.arg(engine, choices = c("latex", "docx", "html"))
  UseMethod("hf_process", x)
}

#' @export
#' @rdname hf_process
#' @keywords internal
hf_process.default <- function(
  x,
  escape_latex = TRUE,
  fontsize = 10,
  engine = "latex"
) {
  if (is.null(x)) {
    return(NULL)
  }
  x
}

#' @export
#' @rdname hf_process
#' @keywords internal
hf_process.character <- function(
  x,
  escape_latex = TRUE,
  fontsize = 10,
  engine = "latex"
) {
  cli::cli_alert_info(
    "Coercing `header` from {.cls {'character'}} to {.cls {'fancyhead'}} with {length(x)} row{?s}"
  )
  lapply(x, fancyrow) |>
    process_rows(
      type = "head",
      escape_latex = escape_latex,
      fontsize = fontsize,
      engine = engine
    )
}

#' @export
#' @rdname hf_process
#' @keywords internal
hf_process.fancyhead <- function(
  x,
  escape_latex = TRUE,
  fontsize = 10,
  engine = "latex"
) {
  process_rows(
    x,
    type = "head",
    escape_latex = escape_latex,
    fontsize = fontsize,
    engine = engine
  )
}

#' @export
#' @rdname hf_process
#' @keywords internal
hf_process.fancyfoot <- function(
  x,
  escape_latex = TRUE,
  fontsize = fontsize,
  engine = "latex"
) {
  process_rows(
    x,
    type = "foot",
    escape_latex = escape_latex,
    fontsize = fontsize,
    engine = engine
  )
}

#' Process list of `fancyrow` objects for different render engines
#'
#' @param x list of `fancyrow` objects
#' @param type Text positioning in the header (`head`) or footer (`foot`) of
#'   document. Defaults to `head`.
#' @inheritParams hf_process
#'
#' @return processed headers and footers for the specified render engine
#' @noRd
process_rows <- function(
  x,
  type = c("head", "foot"),
  escape_latex = TRUE,
  fontsize = 10,
  engine = "latex"
) {
  type <- match.arg(type)

  x_df <- purrr::map_dfr(x, as_tibble_fancyrow)

  switch(
    engine,
    latex = process_rows_latex(x_df, type = type, escape_latex = escape_latex),
    docx = process_rows_docx(x, fontsize = fontsize),
    html = process_rows_html(x_df, type = type)
  )
}


#' Process list of `fancyrow` objects into character string containing latex code
#'
#' @param x list of `fancyrow` objects
#' @param type Text positioning in the header (`head`) or footer (`foot`) of
#'   document. Defaults to `head`.
#' @inheritParams hf_process
#'
#' @return Character string
#' @noRd
process_rows_latex <- function(x, type = c("head", "foot"), escape_latex = TRUE) {
  if (isTRUE(escape_latex)) {
    x <- x |>
      dplyr::mutate(
        # escape latex characters
        dplyr::across(dplyr::everything(), hf_escape)
      )
  }

  x_df <- x |>
    dplyr::mutate(
      dplyr::across(dplyr::everything(), \(x) {
        # replace the page number placeholder with the latex code for page numbering
        stringr::str_replace_all(
          x,
          stringr::fixed("\\_DOCORATOR\\_PAGE\\_PLACEHOLDER\\_"),
          "Page \\thepage\\ of \\pageref*{LastPage}"
        ) |>
        as.character() |>
        tidyr::replace_na("\\phantom{}")
      })
    ) |>
    dplyr::summarise(
      dplyr::across(
        dplyr::everything(),
        \(x) {
          x_braces <- paste0("{", x, "}")
          paste(x_braces, collapse = "\\\\")
        }
      )
    )

  paste0(
    "\\fancy",
    type,
    "[L]{\\begin{tabular}[b]{@{}l@{}}",
    x_df$left,
    "\\end{tabular}}",
    "\\fancy",
    type,
    "[C]{\\begin{tabular}[b]{@{}c@{}}",
    x_df$center,
    "\\end{tabular}}",
    "\\fancy",
    type,
    "[R]{\\begin{tabular}[b]{@{}r@{}}",
    x_df$right,
    "\\end{tabular}}"
  )
}

#' Process list of `fancyrow` objects into `fpar` objects for Word document headers and footers
#'
#' @param x list of `fancyrow` objects
#' @param fontsize Document font size (pt)
#' @inheritParams hf_process
#'
#' @return list of `fpar` objects for Word document headers and footers
#' @noRd
process_rows_docx <- function(x, fontsize = 10) {
  # set header/footer positions
  header_footer_tabs <- officer::fp_tabs(
    officer::fp_tab(pos = 4.5, style = "center"),
    officer::fp_tab(pos = 10, style = "right")
  )

  # font property
  font <- officer::fp_text(font.size = fontsize)

  # create headers from docorator
  fpar_list <- lapply(x, function(row) {
    headers <- c(
      make_hf_run(row$left, font),
      list(officer::run_tab()),
      make_hf_run(row$center, font),
      list(officer::run_tab()),
      make_hf_run(row$right, font)
    )

    do.call(
      officer::fpar,
      c(headers, list(fp_p = officer::fp_par(tabs = header_footer_tabs)))
    )
  })

  fpar_list
}

#' Process list of `fancyrow` objects into character string containing HTML
#'
#' @param x list of `fancyrow` objects
#' @param type Text positioning in the header (`head`) or footer (`foot`) of
#'   document. Defaults to `head`.
#'
#' @return Character string
#' @noRd
process_rows_html <- function(x, type = c("head", "foot")) {
  type <- match.arg(type)

  page_num_placeholder <- "_DOCORATOR_PAGE_PLACEHOLDER_"

  x <- x |>
    dplyr::mutate(
      dplyr::across(dplyr::everything(), \(x) {
        text <- tidyr::replace_na(as.character(x), "")
        has_page_number <- stringr::str_detect(
          text, stringr::fixed(page_num_placeholder)
        )
        text <- htmltools::htmlEscape(text)
        # Retain an invisible marker only. The original text and counters are
        # stored in @page CSS, so ordinary HTML contains no page-number label.
        text[has_page_number] <- '<span class="hf-page-number" hidden aria-hidden="true"></span>'
        text
      })
    )

  row_html <- x |>
    dplyr::mutate(
      left = paste0('<span class="hf-left">', .data$left, '</span>'),
      center = paste0('<span class="hf-center">', .data$center, '</span>'),
      right = paste0('<span class="hf-right">', .data$right, '</span>')
    ) |>
    tidyr::unite(
      "row",
      dplyr::everything(),
      sep = ""
    ) |>
    dplyr::pull("row")

  paste0('<div class="hf-row">', row_html, "</div>") |>
    paste(collapse = "\n")
}

#' Build print-only page counters in CSS page-margin boxes
#'
#' @noRd
html_page_number_css <- function(header, footer, fontsize) {
  placeholder <- "_DOCORATOR_PAGE_PLACEHOLDER_"

  # Escape CSS strings, including '<' so user text cannot close the style tag.
  css_string <- function(text) {
    text |>
      stringr::str_replace_all(stringr::fixed("\\"), "\\\\") |>
      stringr::str_replace_all(stringr::fixed('"'), '\\"') |>
      stringr::str_replace_all(stringr::fixed("\r"), "") |>
      stringr::str_replace_all(stringr::fixed("\n"), "\\a ") |>
      stringr::str_replace_all(stringr::fixed("<"), "\\3c ")
  }

  margin_css <- function(rows, edge) {
    if (is.null(rows)) return(character())
    rows <- purrr::map_dfr(rows, as_tibble_fancyrow)
    vapply(c("left", "center", "right"), function(position) {
      text <- tidyr::replace_na(as.character(rows[[position]]), "")
      numbered <- stringr::str_detect(text, stringr::fixed(placeholder))
      if (!any(numbered)) return("")

      alignment <- ""
      if (edge == "top") {
        # Margin boxes normally sit above the table header. Extend the box
        # into the header by its line height, matching .hf-row's 1.4 rhythm.
        # Keep leading empty rows so a counter in row 2 stays on row 2.
        last_row <- max(which(numbered))
        text[!numbered] <- ""
        text <- text[seq_len(last_row)]
        alignment <- paste0(
          "vertical-align: bottom; margin-bottom: ", -1.4 * last_row, "em; "
        )
      } else {
        text <- text[numbered]
      }

      content <- css_string(paste(text, collapse = "\n")) |>
        stringr::str_replace_all(
          stringr::fixed(placeholder),
          'Page " counter(page) " of " counter(pages) "'
        )
      paste0(
        "@", edge, "-", position, ' { content: "', content, '"; ',
        "font-family: Courier, 'Courier New', monospace; ",
        "font-size: ", fontsize, "pt; font-weight: normal; font-style: normal; ",
        "line-height: 1.4; ", alignment,
        "white-space: pre-wrap; text-align: ", position, "; }"
      )
    }, character(1))
  }

  rules <- c(margin_css(header, "top"), margin_css(footer, "bottom"))
  rules <- rules[nzchar(rules)]
  if (!length(rules)) return("")
  paste0("@page {\n", paste(rules, collapse = "\n"), "\n}")
}

#' Calculate desired header or footer height for the document

#' @param x header or footer
#' @param fontsize Document font size (pt)
#'
#' @return Numeric value
#' @keywords internal
#' @export
#' @examples
#' header <- fancyhead(
#' fancyrow(left = "Protocol: 12345", right = doc_pagenum()),
#' fancyrow(center = "Demographic Summary"))
#'
#' hf_height(header, 10)
#'
hf_height <- function(x, fontsize) {
  UseMethod("hf_height", x)
}

#' @export
#' @rdname hf_height
#' @keywords internal
hf_height.default <- function(x, fontsize) {
  ceiling(fontsize * 1.2)
}

#' @export
#' @rdname hf_height
#' @keywords internal
hf_height.fancyhdr <- function(x, fontsize) {
  if (is.null(x)) {
    return(0)
  }

  # find # of rows
  num_rows <- purrr::map_dfr(x, as_tibble_fancyrow) |> nrow()

  # rough estimate but should be sufficient to avoid the fancyhdr warning
  ceiling(num_rows * fontsize * 1.2)
}

#' escape the latex characters, but keep the output of doc_pagenum unescaped
#' @param x text string to be escaped
#' @noRd
hf_escape <- function(x) {
  latex_text <- gt::escape_latex(x, unicode_conversion = TRUE)

  # keep the display page number unescaped
  page_num_pattern <- c(
    "\\\\textbackslash\\{\\}thepage\\\\textbackslash\\{\\}" = "\\\\thepage\\\\",
    "\\\\textbackslash\\{\\}pageref\\*\\\\\\{LastPage\\\\\\}" = "\\\\pageref*{LastPage}"
  )
  escaped_full <- latex_text |>
    stringr::str_replace_all(page_num_pattern)
}


#' Wrap `fancyrow`s
#'
#' @param x object with `fancyrow`s to wrap
#' @param chars number of characters to wrap on
#'
#' @return `docorator` object with wrapped headers and footers
#' @noRd
#' @keywords internal
#'
#' @examples
#' header <- fancyhead(
#' fancyrow(left = "Protocol: 12345"),
#' fancyrow(center = "Table 1.1 Demographic Summary"))
#'
#' fancywrap(header, 5)
#'
fancywrap <- function(x, chars) {
  UseMethod("fancywrap", x)
}

#' @rdname fancywrap
#' @export
#' @noRd
fancywrap.default <- function(x, chars) {
  if (is.null(x)) {
    return(NULL)
  }
  x
}

#' @rdname fancywrap
#' @export
#' @noRd
fancywrap.fancyrow <- function(x, chars){

  # check chars is numeric length 1 
  if(!is.numeric(chars) || length(chars) != 1){
    cli::cli_abort("The {.arg chars} argument must be a single numeric value, but is {.obj_type_friendly {chars}} length {length(chars)}.",
              call = rlang::caller_env())
  }

  # which elements have strings in them
  str_to_wrap <- which(!is.na(x))
  if (length(str_to_wrap) != 1) {
    # check if the total of the elements are too long for the page
    total_length <- sum(nchar(x[str_to_wrap]))
    total_string <- paste(x[str_to_wrap], collapse = ", ")
    if (total_length > chars) {
      cli::cli_text(
        "Note: Text is only wrapped for `fancyrows` with one element. Your fancyrow text {.arg {total_string}} is over the character limit of {.arg {chars}} and could overrun the page margins."
      )
    }
    wrapped_rows <- list(x)
  } else {
    row <- x[[str_to_wrap]]
    # let stringi do the hard part of the string wrapping
    rows <- stringi::stri_wrap(row, chars, whitespace_only = TRUE)

    wrapped_rows <- lapply(rows, function(x) {
      args <- list(x)
      names(args) <- names(str_to_wrap)
      do.call(fancyrow, args)
    })
  }

  wrapped_rows
}

#' @rdname fancywrap
#' @export
#' @noRd
fancywrap.fancyhead <- function(x, chars) {
  wrapped_headers <- lapply(x, function(row) {
    fancywrap(row, chars)
  })

  do.call(fancyhead, unlist(wrapped_headers, recursive = FALSE))
}

#' @rdname fancywrap
#' @export
#' @noRd
fancywrap.fancyfoot <- function(x, chars) {
  wrapped_footers <- lapply(x, function(row) {
    fancywrap(row, chars)
  })

  do.call(fancyfoot, unlist(wrapped_footers, recursive = FALSE))
}


#' @rdname fancywrap
#' @export
#' @noRd
fancywrap.docorator <- function(x, chars = NULL){

  # calculate if not provided
  if(is.null(chars)){
    # width in pts is roughly 50% font size
    # 1 inch 72 points
    # 11 inch page without margins, 9 inches
    # per page roughly 630 points
    # character width
    ch_width <- x$fontsize * 0.5
    chars <- floor(630 / ch_width)
  }


  if(!is.null(x$header)){
    x$header <- fancywrap(x$header, chars = chars)
  }

  if(!is.null(x$footer)){
    x$footer <- fancywrap(x$footer, chars = chars)
  }

  x
}

#' Build a header/footer run, substituting the page number placeholder if needed
#' @param x text value (may be empty or the page placeholder string)
#' @param font `fp_text` object for styling
#' @noRd
#' @keywords internal
make_hf_run <- function(x, font) {
  if (is.na(x) || is.null(x)) {
    return(list(officer::ftext("", font)))
  }
  if (x == "_DOCORATOR_PAGE_PLACEHOLDER_") {
    return(list(
      officer::ftext("Page ", prop = font),
      officer::run_word_field("PAGE"),
      officer::ftext(" of ", prop = font),
      officer::run_word_field("NUMPAGES")
    ))
  }
  list(officer::ftext(x, font))
}