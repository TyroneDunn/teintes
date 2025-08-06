module ToneMap.Cli.Utils where

import System.Directory ( createDirectory, doesDirectoryExist )

teintesDir = ".teintes/"
dataDir    = ".teintes/data/"

repositoryExists :: IO Bool
repositoryExists = doesDirectoryExist teintesDir
