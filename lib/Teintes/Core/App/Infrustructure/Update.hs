module Teintes.Core.App.Infrustructure.Update where

import Teintes.Core.App.Domain ( Model )
import Teintes.Core.App.Infrustructure.EventChan ( EventChan, readChan, writeChan )
import Teintes.Core.App.Language ( parseEventL, EffectL )
import Control.Monad.Free ( Free( Pure ) )
import Control.Monad.State ( execState )

runUpdate :: (EffectL () -> IO ()) -> Model -> EventChan -> IO ()
runUpdate interpret model eventChan = do
  event <- readChan eventChan
  let (model', effects') = parse event
  interpret effects'
  runUpdate interpret model' eventChan
    where
      parse e = execState (parseEventL e) (model, Pure ())
