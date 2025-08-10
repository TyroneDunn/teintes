module Main ( main ) where

import ToneMap.Cli.Commands ( runCommand )
import ToneMap.Cli.Options ( parseOptions )

{- TODO
   *** Complete Interpreter implementation  (lots of work, more than a single session)
       File data retrieval
       Show data/ format functionality
-}

main :: IO ()
main = runCommand =<< parseOptions
