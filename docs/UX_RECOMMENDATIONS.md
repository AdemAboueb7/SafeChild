# Recommandations UX – SafeChild

## 1. Navigation et transitions
- **Transitions de page** : utiliser des transitions douces (slide, fade) entre les écrans au lieu du changement brutal.
- **Bouton retour** : sur Android, gérer le bouton système "retour" pour éviter de quitter l’app par accident sur l’écran d’accueil.
- **État actif** : garder l’onglet sélectionné visible (déjà en place avec la TabBar).

## 2. Retour utilisateur (feedback)
- **Actions réussies** : afficher un court message (SnackBar) après "Sign In", "Let's go!", "Refresh Snapshot", "Connect Teddy".
- **Chargement** : pour les actions longues (futur : BLE, API), afficher un indicateur (CircularProgressIndicator) ou un skeleton.
- **Erreurs** : en cas de champ vide ou invalide au login, afficher un message clair sous le champ ou en SnackBar.

## 3. Formulaires (Login, Pairing, Success)
- **Clavier** : fermer le clavier au tap en dehors des champs (déjà partiel avec scroll).
- **Champs obligatoires** : indiquer visuellement (astérisque ou label "Requis").
- **Validation** : désactiver "Sign In" tant que email/mot de passe ne sont pas remplis (optionnel).
- **Suivant / Entrée** : `textInputAction: TextInputAction.next` sur l’email, `TextInputAction.done` sur le mot de passe.

## 4. Accessibilité
- **Tailles de touche** : zones cliquables d’au moins 48×48 dp (vérifier les petits boutons et liens).
- **Contraste** : vérifier le ratio texte/fond (surtout mutedForeground sur background).
- **Screen reader** : ajouter `Semantics` / `semanticsLabel` sur les icônes et boutons sans texte (ex. TabBar, retour).

## 5. États vides et erreurs
- **Historique vide** : écran dédié "Aucun événement" avec illustration ou message rassurant.
- **Alertes vides** : message type "You're all caught up!" (déjà prévu dans le design).
- **Pas de device** : dans Settings, si aucun Teddy connecté, afficher un CTA clair "Connect your first device".

## 6. Premier lancement
- **Onboarding** : 2–3 écrans optionnels (présentation SafeChild, permission caméra, notification) avant la Splash/Login.
- **Quick Navigation** : sur la Splash, replier par défaut et/ou indiquer "Pour la démo" pour ne pas perturber les vrais utilisateurs.

## 7. Performance et fluidité
- **Splash** : éviter un temps d’affichage trop long ; si une initialisation est nécessaire, afficher un loader.
- **Images** : quand tu utiliseras de vraies images (caméra, avatars), les mettre en cache et utiliser des placeholders.
- **Listes longues** : History/Alerts en `ListView.builder` pour ne construire que les éléments visibles (déjà scrollable).

## 8. Cohérence
- **Messages** : préférer un ton bienveillant et rassurant ("Your baby, always close").
- **Couleurs** : alerte = rouge, succès = vert, info = bleu (déjà respecté).
- **Espacements** : garder les mêmes paddings (ex. 24/32) partout pour un rythme visuel cohérent.

## 9. Sécurité et confiance
- **Données sensibles** : ne pas logger les mots de passe ; plus tard, utiliser le stockage sécurisé pour les tokens.
- **Permissions** : expliquer pourquoi la caméra / les notifications sont demandées (dialogue ou courte phrase).

## 10. Priorités d’implémentation suggérées
1. **Haute** : Feedback SnackBar sur actions principales, transitions de route, gestion du bouton retour.
2. **Moyenne** : Validation login (message d’erreur), sémantique pour l’accessibilité, états vides.
3. **Basse** : Onboarding, thème sombre complet, animations avancées.
