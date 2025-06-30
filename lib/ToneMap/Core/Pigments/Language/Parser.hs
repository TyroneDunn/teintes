module ToneMap.Core.Pigments.Language.Parser where

import ToneMap.Core.App.Domain ( ID, Model )
import ToneMap.Core.App.Language.Effect
import ToneMap.Core.Pigments.Language.Event

parse :: Model -> PigmentsEvent -> (Model, AppEffectL ())
parse state event =
  case event of
    GetPigmentsRequest    -> parseGetPigmentsRequest state
    GetPigmentRequest pid -> parseGetPigmentRequest state pid
{-  AddPigmentRequest    -> (state,[])
    ModifyPigmentRequest -> (state,[])
    RemovePigmentRequest -> (state,[])
    _ -> (state, [unhandledEvent (PEv event)])  -}

parseGetPigmentsRequest :: Model -> (Model, AppEffectL ())
parseGetPigmentsRequest s = (s, unhandledEvent)

parseGetPigmentRequest :: Model -> ID -> (Model, AppEffectL ())
parseGetPigmentRequest s pid = (s, mkGetPigmentScript pid)

mkGetPigmentScript :: ID -> AppEffectL ()
mkGetPigmentScript pid = do
  ep <- loadPigment pid
  case ep of
    Left  err -> throwError err
    Right p   -> render (show p)
