module Main ( main ) where

import Teintes.CLI

main :: IO ()
main = parseOptions >>= run
