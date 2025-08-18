module Teintes.Cli.Options ( parseOptions ) where

import Teintes.Cli.Domain
  ( Command(..)
  , Resource(..)
  , ColourArgs(..)
  , MixtureArgs(..)
  , MixtureUnitArgs(..)
  , PigmentArgs(..)
  , ResourceId(..)
  , ShowResourceArgs(..) )
import Options.Applicative

parseOptions :: IO Command
parseOptions = execParser optionsInfo

optionsInfo :: ParserInfo Command
optionsInfo = info (commandParser <**> helper <**> simpleVersioner "0.0.1")
  (  fullDesc
  <> progDesc "Pour la recherche de demi-teintes"
  <> header "teintes"  )

commandParser :: Parser Command
commandParser = hsubparser
  (  command "init" (info (pure Init)         (progDesc "Create Teites repository"))
  <> command "add"  (info addCommandParser    (progDesc "Add resource"))
  <> command "rm"   (info removeCommandParser (progDesc "Remove resource"))
  <> command "mod"  (info modifyCommandParser (progDesc "Modify resource"))
  <> command "show" (info showCommandParser   (progDesc "Show resource"))  )

addCommandParser :: Parser Command
addCommandParser = Add <$> hsubparser
  (  command "colour"  (info (Colour      <$> colourArgsParser)      (progDesc "Add colour resource"))
  <> command "mixture" (info (Mixture     <$> mixtureArgsParser)     (progDesc "Add mixture resource"))
  <> command "munit"   (info (MixtureUnit <$> mixtureUnitArgsParser) (progDesc "Append mixture unit resource"))
  <> command "pigment" (info (Pigment     <$> pigmentArgsParser)     (progDesc "Add pigment resource"))
  <> help "Add resource: pigment | mixture | munit | colour" )

removeCommandParser :: Parser Command
removeCommandParser = Remove <$> hsubparser
  (  command "colour"  (info (ColourId  <$> idParser) (progDesc "Remove colour resource"))
  <> command "mixture" (info (MixtureId <$> idParser) (progDesc "Remove mixture resource"))
  <> command "pigment" (info (PigmentId <$> idParser) (progDesc "Remove pigment resource"))
  <> help "Remove resource: pigment | mixture | colour" )

modifyCommandParser :: Parser Command
modifyCommandParser = Modify <$> hsubparser
  (  command "colour"  (info (Colour      <$> colourArgsParser)      (progDesc "Modify colour resource"))
  --  <> command "mixture" (info (Mixture     <$> mixtureArgsParser)     (progDesc "Modify mixture resource"))
  --  <> command "munit"   (info (MixtureUnit <$> mixtureUnitArgsParser) (progDesc "Append mixture unit resource"))
  <> command "pigment" (info (Pigment     <$> pigmentArgsParser)     (progDesc "Modify pigment resource"))
  <> help "Modify resource: pigment | mixture | colour" )

showCommandParser :: Parser Command
showCommandParser = Show <$> hsubparser
  (  command "colours"  (info showColoursArgsParser  (progDesc "Show colours resources"))
  <> command "colour"   (info showColourArgsParser   (progDesc "Show colour resource"))
  <> command "mixtures" (info showMixturesArgsParser (progDesc "Show mixtures resources"))
  <> command "mixture"  (info showMixtureArgsParser  (progDesc "Show mixture resource"))
  <> command "pigments" (info showPigmentsArgsParser (progDesc "Show pigments resources"))
  <> command "pigment"  (info showPigmentArgsParser  (progDesc "Show pigment resource"))
  <> help "Show resource: pigment | mixture | colour" )

showColoursArgsParser :: Parser ShowResourceArgs
showColoursArgsParser = pure ShowColoursArgs

showColourArgsParser :: Parser ShowResourceArgs
showColourArgsParser = ShowColourArgs <$> idParser

showMixturesArgsParser :: Parser ShowResourceArgs
showMixturesArgsParser = pure ShowMixturesArgs

showMixtureArgsParser :: Parser ShowResourceArgs
showMixtureArgsParser = ShowMixtureArgs <$> idParser

showPigmentsArgsParser :: Parser ShowResourceArgs
showPigmentsArgsParser = pure ShowPigmentsArgs

showPigmentArgsParser :: Parser ShowResourceArgs
showPigmentArgsParser = ShowPigmentArgs <$> idParser

idParser :: Parser String
idParser = strOption (long "id" <> metavar "ID" <> help "Resource ID")

colourArgsParser :: Parser ColourArgs
colourArgsParser
  =   (PureArgs   <$> strOption (long "pcid" <> metavar "ID"        <> help "Colour ID")
                  <*> strOption (long "pid"  <> metavar "PIGMENTID" <> help "Pigment ID"))
  <|> (ImpureArgs <$> strOption (long "icid" <> metavar "ID"        <> help "Colour ID")
                  <*> strOption (long "mid"  <> metavar "MIXTUREID" <> help "Mixture ID"))

mixtureArgsParser :: Parser MixtureArgs
mixtureArgsParser = MixtureArgs
  <$> strOption (long "id"   <> metavar "ID"           <> help "Mixture ID")

mixtureUnitArgsParser :: Parser MixtureUnitArgs
mixtureUnitArgsParser = MixtureUnitArgs
  <$> strOption   (long "mid"      <> metavar "Mixture ID" <> help "Mixture ID")
  <*> strOption   (long "type"     <> metavar "TYPE"       <> help "Mixture Unit Type, pigment | mixture")
  <*> strOption   (long "uid"      <> metavar "Unit ID"    <> help "Mixture Unit ID")
  <*> option auto (long "quantity" <> metavar "QUANTITY"   <> help "Mixture Unit Quantity")

pigmentArgsParser :: Parser PigmentArgs
pigmentArgsParser = PigmentArgs
  <$> strOption (long "id"   <> metavar "ID"           <> help "Pigment ID")
  <*> strOption (long "name" <> metavar "NAME"         <> help "Pigment Name")
  <*> strOption (long "code" <> metavar "CODE"         <> help "Pigment Code")
  <*> strOption (long "man"  <> metavar "MANUFACTURER" <> help "Pigment Manufacturer")
  <*> strOption (long "ser"  <> metavar "SERIES"       <> help "Pigment Series")
