module Main ( main ) where

import ToneMap.Core.App ( Model(..), configureStdCli, runUpdate, writeChan )
import ToneMap.Cli.Interpreter ( interpretEffectL )
import ToneMap.Cli.Runtime ( Runtime(..), newRuntime )
import Options.Applicative 
import Data.Char ( toUpper )

{- TODO
   Extract Options parsing logic
   Create Generic CLI Frontend Template
-}

-- CLI Domain
data Command
  = Command Resource
  | Init
  deriving (Read,Show)


data Resource = Pigment | Mixture | Colour
  deriving (Read,Show)

parseResource :: ReadM Resource
parseResource = eitherReader (\arg ->
  case map toUpper arg of
    "COLOUR"  -> Right Colour
    "MIXTURE" -> Right Mixture
    "PIGMENT" -> Right Pigment
    _         -> Left "Resource must be one of: Pigment, Mixture, Colour")


-- CLI App
-- I feel like this section can be simplified, I just don't understand the API well enough yet in order to simplify it.
data Options = CommandOption Command | MetaOption
  deriving (Read,Show)

optsInfo :: ParserInfo Options
optsInfo = info (optsParser <**> helper <**> simpleVersioner "0.0.1")
  (  fullDesc
  <> progDesc "Pour la recherche de demi-teintes" )

optsParser :: Parser Options
optsParser =  CommandOption <$> commandParser

commandParser :: Parser Command
commandParser = hsubparser
  (  command "init"   (info (pure Init)      (progDesc "Create an empty Teites repository"))
  <> command "add"    (info addCommandParser (progDesc "Add resource to repository"))
  <> command "rm"     (info addCommandParser (progDesc "Remove resource to repository")) -- TODO - use remove resource parser
  <> command "update" (info addCommandParser (progDesc "Update resource"))
  <> command "show"   (info addCommandParser (progDesc "Show resource"))  )

addCommandParser :: Parser Command
addCommandParser = Command <$> argument parseResource
  (  metavar "RESOURCE"
  <> help "Resource to select: pigment | mixture | colour" )



---

main :: IO ()
main = do
  opts <- execParser optsInfo
  print opts
  runtime@(Runtime eventChan _) <- newRuntime
  initialiseApp eventChan
  runUpdate (interpretEffectL runtime) Model eventChan
    where
      initialiseApp eventChan = writeChan eventChan configureStdCli


---
