# Assistance in setting up via ChatGPT
# Note: install packages and options as seen below are suggestions
# from ChatGPT to fit my version of R so I can load the dataset.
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

# Loading the packages

library(zoo)
library(xts)

# Installing CASdatasets now that the necessary libraries are installed.

install.packages(
  "CASdatasets",
  repos = "https://dutangc.perso.math.cnrs.fr/RRepository/pub/",
  type = "source",
  dependencies = FALSE
)

# Loading the package

library(CASdatasets)

data(package = "CASdatasets")

# Viewing the data
data(usMVTA)
summary(usMVTA)
head(usMVTA)
