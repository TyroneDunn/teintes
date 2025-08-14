module Main ( main ) where

import Teintes.Cli.Commands
import Teintes.Cli.Options

main :: IO ()
main = parseOptions >>= run
