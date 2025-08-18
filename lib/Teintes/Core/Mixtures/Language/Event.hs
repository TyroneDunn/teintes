{-# LANGUAGE GADTs #-}
module Teintes.Core.Mixtures.Language.Event where

import Teintes.Core.App.Domain
import Teintes.Core.Mixtures.Domain
import Control.Monad.Free ( Free(..) )

type MixturesStoreL = Free MixturesStoreF

data MixturesStoreF next
  = forall a. ParseMixturesStoreApi (MixturesStoreApiL a) (a -> next)

instance Functor MixturesStoreF where
  fmap g (ParseMixturesStoreApi script next) = ParseMixturesStoreApi script (g . next)

parseMixturesStoreApi :: MixturesStoreApiL a -> MixturesStoreL a
parseMixturesStoreApi script = Free (ParseMixturesStoreApi script Pure)


type MixturesStoreApiL = Free MixturesStoreApiF

data MixturesStoreApiF next
  = ShowMixturesRequest (() -> next)
  | ShowMixtureRequest ID (() -> next)
  | StoreMixtureRequest ID Mixture (() -> next)
  | AppendMixtureUnitRequest ID MixtureUnit (() -> next)
  | RemoveMixtureRequest ID (() -> next)

instance Functor MixturesStoreApiF where
  fmap g (ShowMixturesRequest next) = ShowMixturesRequest (g . next)
  fmap g (ShowMixtureRequest mid next) = ShowMixtureRequest mid (g . next)
  fmap g (StoreMixtureRequest mid m next) = StoreMixtureRequest mid m (g . next)
  fmap g (AppendMixtureUnitRequest mid mu next) = AppendMixtureUnitRequest mid mu (g . next)
  fmap g (RemoveMixtureRequest mid next) = RemoveMixtureRequest mid (g . next)

requestShowMixtures :: MixturesStoreApiL ()
requestShowMixtures = Free (ShowMixturesRequest Pure)

requestShowMixture :: ID -> MixturesStoreApiL ()
requestShowMixture mid = Free (ShowMixtureRequest mid Pure)

requestStoreMixture :: ID -> Mixture -> MixturesStoreApiL ()
requestStoreMixture mid m = Free (StoreMixtureRequest mid m Pure)

requestAppendMixtureUnit :: ID -> MixtureUnit -> MixturesStoreApiL ()
requestAppendMixtureUnit mid mu = Free (AppendMixtureUnitRequest mid mu Pure)

requestRemoveMixture :: ID -> MixturesStoreApiL ()
requestRemoveMixture mid = Free (RemoveMixtureRequest mid Pure)
