# assistance in setting up via AI
# required pre-downloads

options(download.file.method = "wininet")

install.packages(
  "zoo",
  repos = "https://cran.r-project.org",
  type = "binary"
)

install.packages(
  "xts",
  repos = "https://cran.r-project.org",
  type = "binary"
)

library(zoo)
library(xts)

install.packages(
  "CASdatasets",
  repos = "https://dutangc.perso.math.cnrs.fr/RRepository/pub/",
  type = "source",
  dependencies = FALSE
)

library(CASdatasets)

data(package = "CASdatasets")

data(usMVTA)
summary(usMVTA)
head(usMVTA)
