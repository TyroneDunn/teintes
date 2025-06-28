module CLI.Mixtures.Utils where

import CLI.App.Utils
import Core.App.Lang (AppM, throwError)
import Core.Mixtures.Domain
import Core.Mixtures.Language.Utils
import Common.ID (ID)
import Common.Result (AppError(..))

queryMixtureUnit :: AppM MixtureUnit
queryMixtureUnit = do
  t  <- queryMixtureUnitType
  id <- queryID
  ensureMixtureUnitExists id t
  q  <- queryQuantity
  return (MixtureUnit (t id) q)

-- TODO - improve ui
queryMixtureDefinition :: AppM Mixture
queryMixtureDefinition = do
  putLine "Define Mixture"
  mixture []
  where
    mixture :: Mixture -> AppM Mixture
    mixture mus = do
      mu <- queryMixtureUnit
      putLine "Add another mixture unit? (yes or no)"
      option <- getOption
      case option of
        "yes" -> mixture (mus ++ [mu])
        "no"  -> return (mus ++ [mu]) 

queryMixtureUnitType :: AppM (ID -> MixtureUnitType)
queryMixtureUnitType = do
  putLine "Mixture Unit Type: "
  putLine "(1) Mixture"
  putLine "(2) Pigment"
  unitOption <- getOption
  case unitOption of
    "1" -> return MUMixture
    "2" -> return MUPigment
    _   -> throwError (InvalidInput "Invalid mixture unit type selection.")


-- todo - improve output formatting
putMapView :: MixtureMap -> AppM ()
putMapView = putLine . show

putMixtureRecordView :: (ID, Mixture) -> AppM ()
putMixtureRecordView (id, mixture) = do
  putLine ("Mixture '" ++ id ++ "':")
  putLine (show mixture)
