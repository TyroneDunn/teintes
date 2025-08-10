module ToneMap.Cli.Commands where

import ToneMap.Cli.Domain
import ToneMap.Cli.Utils ( repositoryExists )
import ToneMap.Cli.Runtime ( newRuntime )
import ToneMap.Cli.Commands.Init ( initialiseRepository )
import ToneMap.Cli.Interpreter ( interpretEffectL )
import ToneMap.Cli.Runtime ( Runtime(..), newRuntime )
import ToneMap.Core.App
import qualified ToneMap.Core.Colours as Core
import qualified ToneMap.Core.Mixtures as Core 
import qualified ToneMap.Core.Pigments as Core

import Control.Monad.Free ( Free( Pure ) )
import Control.Monad.State ( execState )
import Data.Either.Validation ( Validation(..) )

-- TODO - *** Improve error logging format

interpret :: EventL () -> IO ()
interpret script = do
  let (_, effects) = parse script
  runtime <- newRuntime
  interpretEffectL runtime effects
    where
      parse e = execState (parseEventL e) (initialModel, Pure ())

runCommand :: Command -> IO ()
runCommand Init = initialiseRepository

runCommand c = do
  exists <- repositoryExists
  if exists
    then dispatchCommand c
    else putStrLn "[Error] - Teintes repository does not exist. Run `teintes init`"

dispatchCommand :: Command -> IO ()
dispatchCommand (Add (Colour (PureArgs pcid pid)))
  = case (sequenceA [mkID' pcid, mkID' pid]) of
      Success ids -> interpret (requestStoreColour (ids!!0) (Core.Pure (ids!!1)))
      Failure errs -> mapM_ (putStrLn . show) errs

dispatchCommand (Add (Colour (ImpureArgs icid mid)))
  = case (sequenceA [mkID' icid, mkID' mid]) of
      Success ids -> interpret (requestStoreColour (ids!!0) (Core.Impure (ids!!1)))
      Failure errs -> mapM_ (putStrLn . show) errs

dispatchCommand (Add (Mixture args))
  = case mkID' (mid args) of
      Success id -> interpret (requestStoreMixture id [])
      Failure errs -> mapM_ (putStrLn . show) errs
  
dispatchCommand (Add (MixtureUnit args)) -- = putStrLn (show args)
  = case (sequenceA [mkID' (targetId args), mkID' (unitId args)]) of
      Success ids -> do
        case unitType args of
          "pigment" -> interpret (requestAppendMixtureUnit (ids!!0) (Core.MixtureUnit (Core.MUPigment (ids!!1)) (quantity args)))
          "mixture" -> interpret (requestAppendMixtureUnit (ids!!0) (Core.MixtureUnit (Core.MUMixture (ids!!1)) (quantity args)))
          _  -> putStrLn "Invalid mixture unit type. Use either 'pigment' or 'mixture'"
      Failure errs -> mapM_ (putStrLn . show) errs

dispatchCommand (Add (Pigment args))
  = case mkID' (pid args) of
      Success id -> interpret (requestStorePigment (id) pigment)
      Failure errs -> mapM_ (putStrLn . show) errs
      where
        pigment = Core.Pigment (name args) (code args) (manufacturer args) (series args)


dispatchCommand (Remove (ColourId id))
  = case mkID' id of
      Success id' -> interpret (requestRemoveColour id')
      Failure errs -> mapM_ (putStrLn . show) errs

dispatchCommand (Remove (MixtureId id))
  = case mkID' id of
      Success id' -> interpret (requestRemoveMixture id')
      Failure errs -> mapM_ (putStrLn . show) errs

dispatchCommand (Remove (PigmentId id))
  = case mkID' id of
      Success id' -> interpret (requestRemovePigment id')
      Failure errs -> mapM_ (putStrLn . show) errs


dispatchCommand (Update (Colour (PureArgs pcid pid)))
  = case (sequenceA [mkID' pcid, mkID' pid]) of
      Success ids -> interpret (requestModifyColour (ids!!0) (Core.Pure (ids!!1)))
      Failure errs -> mapM_ (putStrLn . show) errs

dispatchCommand (Update (Colour (ImpureArgs icid mid)))
  = case (sequenceA [mkID' icid, mkID' mid]) of
      Success ids -> interpret (requestModifyColour (ids!!0) (Core.Impure (ids!!1)))
      Failure errs -> mapM_ (putStrLn . show) errs

dispatchCommand (Update (Pigment args))
  = case mkID' (pid args) of
      Success pid' -> interpret (requestModifyPigment pid' pigment)
      Failure errs -> mapM_ (putStrLn . show) errs
      where
        pigment = Core.Pigment (name args) (code args) (manufacturer args) (series args)


dispatchCommand (Show (ShowColoursArgs)) = interpret requestLoadColours

dispatchCommand (Show (ShowColourArgs cid))
  = case mkID' cid of
      Success cid' -> interpret (requestLoadColour cid')
      Failure errs -> mapM_ (putStrLn . show) errs

dispatchCommand (Show (ShowMixturesArgs))     = interpret requestLoadMixtures

dispatchCommand (Show (ShowMixtureArgs mid))
  = case mkID' mid of
      Success mid' -> interpret (requestLoadColour mid')
      Failure errs -> mapM_ (putStrLn . show) errs

dispatchCommand (Show (ShowPigmentsArgs)) = interpret requestLoadPigments

dispatchCommand (Show (ShowPigmentArgs pid))
  = case mkID' pid of
      Success pid' -> interpret (requestLoadPigment pid')
      Failure errs -> mapM_ (putStrLn . show) errs
