module ToneMap.Core.Pigments.Language.Parser where

import ToneMap.Core.App.Domain ( ID, Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( loadPutPigment, loadPutPigments )
import ToneMap.Core.Pigments.Language.Event
  ( PigmentsStoreApiL, PigmentsStoreApiF(..) )
import Control.Monad.Free ( Free(..) )

parsePigmentsStoreApi :: Model -> EffectL a -> PigmentsStoreApiL () -> (Model, EffectL ())
parsePigmentsStoreApi model effects (Free (LoadPigmentRequest pid _))
  = let (model', effects') = parseLoadPigmentRequest model pid
    in  (model', effects >> effects')
 
parsePigmentsStoreApi model effects (Free (LoadPigmentsRequest _))
  = let (model', effects') = parseLoadPigmentsRequest model
    in  (model', effects >> effects')

{-  AddPigmentRequest    -> (model,[])
    ModifyPigmentRequest -> (model,[])
    RemovePigmentRequest -> (model,[])
    _ -> (model, [unhandledEvent (PEv event)])  -}


parseLoadPigmentRequest :: Model -> ID -> (Model, EffectL ())
parseLoadPigmentRequest model pid = (model, loadPutPigment pid)

parseLoadPigmentsRequest :: Model -> (Model, EffectL ())
parseLoadPigmentsRequest model = (model, loadPutPigments)
