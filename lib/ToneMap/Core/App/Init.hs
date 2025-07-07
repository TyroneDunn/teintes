module ToneMap.Core.App.Init where

import ToneMap.Core.App.Language.Event ( EventL )
import System.IO ( stdin )

init :: EventL ()
init = do
  requestNewInputSource stdin
  requestStartListening
