module ToneMap.Core.Mixtures.Language.Event where

import ToneMap.Core.App.Domain ( Error, ID, StoreSchema(..) )
import ToneMap.Core.Pigments.Domain ( Pigment, PigmentsMap )
import Control.Monad.Free ( Free(..) )

data MixturesStoreDeclarationF next
  = DeclareStore StoreSchema (() -> next)

instance Functor MixturesStoreDeclarationF where
  fmap g (DeclareStore schema next) = DeclareStore schema (g . next)

type MixturesStoreDeclarationL = Free MixturesStoreDeclarationF

declareMixturesFileStore :: FilePath -> MixturesStoreDeclarationL ()
declareMixturesFileStore filePath = Free (DeclareStore (FileStoreSchema filePath) Pure)
