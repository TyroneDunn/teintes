module ToneMap.Cli.Options where

import ToneMap.Cli.Domain ( Command(..), Resource(..) )
import Options.Applicative
import Data.Char ( toUpper )

parseOptions :: IO Command
parseOptions = execParser optionsInfo

optionsInfo :: ParserInfo Command
optionsInfo = info (commandParser <**> helper <**> simpleVersioner "0.0.1")
  (  fullDesc
  <> progDesc "Pour la recherche de demi-teintes"  )

commandParser :: Parser Command
commandParser = hsubparser
  (  command "init"   (info (pure Init)      (progDesc "Create an empty Teites repository"))
  <> command "add"    (info addCommandParser (progDesc "Add resource to repository"))
  <> command "rm"     (info addCommandParser (progDesc "Remove resource to repository")) -- TODO - use remove resource parser
  <> command "update" (info addCommandParser (progDesc "Update resource"))
  <> command "show"   (info addCommandParser (progDesc "Show resource"))  )

addCommandParser :: Parser Command
addCommandParser = Add <$> argument parseResource
  (  metavar "RESOURCE"
  <> help "Resource to select: pigment | mixture | colour" )

removeCommandParser :: Parser Command
removeCommandParser = Remove <$> argument parseResource
  (  metavar "RESOURCE"
  <> help "Resource to select: pigment | mixture | colour" )

updateCommandParser :: Parser Command
updateCommandParser = Update <$> argument parseResource
  (  metavar "RESOURCE"
  <> help "Resource to select: pigment | mixture | colour" )

showCommandParser :: Parser Command
showCommandParser = Show <$> argument parseResource
  (  metavar "RESOURCE"
  <> help "Resource to select: pigment | mixture | colour" )

parseResource :: ReadM Resource
parseResource = eitherReader (\arg ->
  case map toUpper arg of
    "COLOUR"  -> Right Colour
    "MIXTURE" -> Right Mixture
    "PIGMENT" -> Right Pigment
    _         -> Left "Resource must be one of: pigment, mixture, colour")
