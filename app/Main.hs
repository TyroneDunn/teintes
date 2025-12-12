module Main ( main ) where

import Teintes.Cli

main :: IO ()
main = parseOptions >>= run
