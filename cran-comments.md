Dear CRAN maintainers,

This release removes a default server that is no longer available, and handles
unavailable web services without errors. Other changes are described in NEWS.md.

## Test environments

* local: Ubuntu 26.04, R 4.6.2
* GitHub Actions: macOS (release), Windows (release), Ubuntu (devel, release,
  oldrel)

## R CMD check results

0 errors | 0 warnings | 0 notes

## Reverse dependencies

taxalight was checked with this version. There were no new problems. bdc lists
contentid in Suggests, but does not use it in its code or documentation, so it
was not checked.

Carl
