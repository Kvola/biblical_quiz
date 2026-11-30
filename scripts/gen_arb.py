#!/usr/bin/env python3
"""Source unique des textes de l'interface -> lib/l10n/app_fr.arb et app_en.arb.

    python3 scripts/gen_arb.py && flutter gen-l10n
"""
import json
import pathlib
import re

S = {
    'appTitle': ('Quiz Biblique', 'Bible Quiz'),
    'tagline': ('Lire et comprendre la Bible', 'Read and understand the Bible'),
    # Navigation
    'navHome': ('Accueil', 'Home'),
    'navPaths': ('Parcours', 'Paths'),
    'navBible': ('Bible', 'Bible'),
    'navProgress': ('Progrès', 'Progress'),
    # Commun
    'close': ('Fermer', 'Close'),
    'cancel': ('Annuler', 'Cancel'),
    'confirm': ('Confirmer', 'Confirm'),
    'retry': ('Réessayer', 'Try again'),
    'loadError': ('Le contenu n’a pas pu être chargé.', 'The content could not be loaded.'),
    'copied': ('Copié', 'Copied'),
    'copy': ('Copier', 'Copy'),
    'share': ('Partager', 'Share'),
    'addFavorite': ('Mettre de côté', 'Save verse'),
    'removeFavorite': ('Retirer des versets mis de côté', 'Remove from saved verses'),
    'favoriteAdded': ('Verset mis de côté', 'Verse saved'),
    'favoriteRemoved': ('Verset retiré', 'Verse removed'),
    'undo': ('Annuler', 'Undo'),
    'questionsCount': ('{count, plural, =1{1 question} other{{count} questions}}',
                       '{count, plural, =1{1 question} other{{count} questions}}'),
    'versesCount': ('{count, plural, =1{1 verset} other{{count} versets}}',
                    '{count, plural, =1{1 verse} other{{count} verses}}'),
    # Premier lancement
    'welcomeTitle': ('Bienvenue', 'Welcome'),
    'welcomeIntro': ('Ce quiz est un compagnon de lecture : il vous aide à découvrir ce dont parle la Bible.',
                     'This quiz is a reading companion: it helps you discover what the Bible is about.'),
    'welcomeStep1': ('Lisez un court passage, directement dans l’application.',
                     'Read a short passage, right in the app.'),
    'welcomeStep2': ('Répondez à quelques questions pour vérifier ce que vous avez compris.',
                     'Answer a few questions to check what you understood.'),
    'welcomeStep3': ('Chaque réponse est expliquée et renvoie au verset.',
                     'Every answer is explained and points to the verse.'),
    'welcomeOffline': ('Tout fonctionne sans Internet. Textes : Louis Segond 1910 (français) et King James 1769 (anglais).',
                       'Everything works offline. Texts: Louis Segond 1910 (French) and King James 1769 (English).'),
    'chooseLanguage': ('Langue', 'Language'),
    'start': ('Commencer', 'Start'),
    # Accueil
    'streakDays': ('{count, plural, =1{1 jour de suite} other{{count} jours de suite}}',
                   '{count, plural, =1{1 day in a row} other{{count} days in a row}}'),
    'streakStart': ('Commencez votre série aujourd’hui', 'Start your streak today'),
    'streakKeep': ('Lisez aujourd’hui pour garder votre série', 'Read today to keep your streak'),
    'streakDone': ('Bravo, vous avez lu aujourd’hui', 'Well done, you read today'),
    'continueTitle': ('Continuer', 'Continue'),
    'startTitle': ('Pour commencer', 'Get started'),
    'allDone': ('Vous avez terminé tous les parcours. Refaites vos leçons préférées ou lisez librement la Bible.',
                'You have finished every path. Revisit your favourite lessons or read the Bible freely.'),
    'lessonStart': ('Lire et répondre', 'Read and answer'),
    'reviewTitle': ('À revoir', 'Review'),
    'reviewDue': ('{count, plural, =1{1 question à revoir aujourd’hui} other{{count} questions à revoir aujourd’hui}}',
                  '{count, plural, =1{1 question to review today} other{{count} questions to review today}}'),
    'reviewStart': ('Réviser', 'Review'),
    'verseOfDay': ('Verset du jour', 'Verse of the day'),
    'challengeTitle': ('Dans quel livre ?', 'Which book?'),
    'challengeSubtitle': ('Retrouvez le livre d’où vient chaque verset.', 'Find the book each verse comes from.'),
    'challengeQuestion': ('Dans quel livre se trouve ce verset ?', 'Which book is this verse from?'),
    'play': ('Jouer', 'Play'),
    'settings': ('Réglages', 'Settings'),
    # Parcours
    'pathsTitle': ('Parcours', 'Paths'),
    'lessonsProgress': ('{done} / {total} leçons', '{done} / {total} lessons'),
    'booksPathTitle': ('Les 66 livres', 'The 66 books'),
    'booksPathSubtitle': ('Une fiche par livre : de quoi il parle, qui l’a écrit, et quelques questions.',
                          'One page per book: what it is about, who wrote it, and a few questions.'),
    'bestScore': ('Meilleur score : {score} / {total}', 'Best score: {score} / {total}'),
    'oldTestament': ('Ancien Testament', 'Old Testament'),
    'newTestament': ('Nouveau Testament', 'New Testament'),
    # Leçon
    'readTitle': ('À lire', 'Read'),
    'introTitle': ('Avant de lire', 'Before you read'),
    'goToQuestions': ('J’ai lu : aux questions ({count})', 'I’ve read it: to the questions ({count})'),
    'showParallel': ('Afficher aussi l’autre traduction', 'Also show the other translation'),
    'questionOf': ('Question {index} sur {total}', 'Question {index} of {total}'),
    'trueLabel': ('Vrai', 'True'),
    'falseLabel': ('Faux', 'False'),
    'correct': ('Bonne réponse !', 'Correct!'),
    'incorrect': ('Pas tout à fait', 'Not quite'),
    'correctAnswerWas': ('La bonne réponse : {answer}', 'The right answer: {answer}'),
    'readVerse': ('Lire {ref}', 'Read {ref}'),
    # Numérotation des Segond imprimées (affichée en français seulement)
    'printedRef': ('Segond imprimée : {ref}', 'Printed Segond: {ref}'),
    'printedNoteTitle': ('Numéros des versets', 'Verse numbers'),
    'printedNoteBody': (
        'Les numéros de versets de l’application suivent ceux de la King James, pour que le français et l’anglais '
        'aient les mêmes références.\n\nBeaucoup de Bibles Segond imprimées numérotent quelques passages autrement. '
        'Dans les Psaumes surtout, le titre du psaume y compte souvent comme verset 1 : le Psaume 19:7 de '
        'l’application est le Psaume 19:8 dans votre Bible.\n\nQuand c’est le cas, l’application indique aussi '
        'le numéro de la Segond imprimée.',
        'Verse numbers in the app follow the King James Version, so that French and English share the same '
        'references.\n\nMany printed French Segond Bibles number a few passages differently. In the Psalms '
        'especially, the psalm’s title often counts as verse 1: Psalm 19:7 in the app is Psalm 19:8 in a printed '
        'Segond.\n\nWhen that happens, the app also shows the printed Segond number.'),
    'printedChapterBanner': (
        'Dans une Segond imprimée, les versets de ce chapitre sont numérotés autrement. Touchez un verset pour voir son numéro sur papier.',
        'In a printed Segond, the verses of this chapter are numbered differently. Tap a verse to see its printed number.'),
    'printedMore': ('En savoir plus', 'Learn more'),
    # Bandeau « nouvelle version » et installation web (lib/core/app_update.dart)
    'updateAvailable': ('Version {version} disponible',
        'Version {version} available'),
    'updateRequired': ('Mise à jour obligatoire : version {version}',
        'Update required: version {version}'),
    'updateRequiredHint': ('Cette version n’est plus prise en charge : installez la nouvelle pour continuer.',
        'This version is no longer supported: install the new one to continue.'),
    'updateDownload': ('Télécharger',
        'Download'),
    'updateLater': ('Plus tard',
        'Later'),
    'webInstallTitle': ('Installez l’application Android',
        'Install the Android app'),
    'webInstallBody': ('Plus fluide au quotidien, et vos données ne dépendent plus du navigateur.',
        'Smoother every day, and your data no longer depends on the browser.'),
    'webInstallAction': ('Installer',
        'Install'),
    'homeScreenTitle': ('Ajoutez l’application à l’écran d’accueil',
        'Add the app to your Home Screen'),
    'homeScreenBody': ('Touchez Partager (le carré avec une flèche), puis « Sur l’écran d’accueil ». L’application s’ouvrira en plein écran et vos données seront mieux conservées.',
        'Tap Share (the square with an arrow), then “Add to Home Screen”. The app will open full screen and your data will be kept more reliably.'),
    'homeScreenDismiss': ('Compris',
        'Got it'),
    # Notes de prédication
    'navNotes': ('Notes', 'Notes'),
    'notesTitle': ('Notes de prédication', 'Sermon notes'),
    'notesEmptyTitle': ('Aucune note pour l’instant', 'No notes yet'),
    'notesEmptyBody': ('Pendant une prédication, notez ce que vous retenez et associez-y les passages lus. '
                       'Vos notes restent sur votre téléphone.',
                       'During a sermon, write down what you take away and link the passages that were read. '
                       'Your notes stay on your phone.'),
    'notesNew': ('Nouvelle note', 'New note'),
    'notesSearch': ('Rechercher dans mes notes', 'Search my notes'),
    'notesNoMatch': ('Aucune note ne correspond.', 'No note matches.'),
    'noteUntitled': ('Sans titre', 'Untitled'),
    'noteTitleHint': ('Titre ou thème de la prédication', 'Sermon title or theme'),
    'notePreacherHint': ('Prédicateur', 'Preacher'),
    'notePlaceHint': ('Lieu, Église', 'Place, church'),
    'noteDateTooltip': ('Jour de la prédication', 'Day of the sermon'),
    'notePassages': ('Passages', 'Passages'),
    'noteAddPassage': ('Ajouter un passage', 'Add a passage'),
    'noteBody': ('Notes', 'Notes'),
    'noteBodyHint': ('Ce que vous retenez… Les références que vous tapez (Jean 3:16, Ps 23) sont repérées.',
                     'What you take away… References you type (John 3:16, Ps 23) are detected.'),
    'noteFoundRefs': ('Repérés dans vos notes : touchez pour ajouter', 'Found in your notes: tap to add'),
    'noteReadPassages': ('Lire les passages', 'Read the passages'),
    'noteDelete': ('Supprimer la note', 'Delete note'),
    'noteDeleted': ('Note supprimée', 'Note deleted'),
    'noteAutosave': ('Enregistrée automatiquement', 'Saved automatically'),
    'notePassageRemoved': ('Passage retiré', 'Passage removed'),
    'notePassageAdded': ('Passage ajouté', 'Passage added'),
    'noteShareFooter': ('Notes prises avec Quiz Biblique', 'Notes taken with Bible Quiz'),
    'keepScreenOnSetting': ('Garder l’écran allumé', 'Keep the screen on'),
    'keepScreenOnHint': ('Tant qu’une note de prédication est ouverte, le téléphone ne se verrouille pas.',
                         'While a sermon note is open, the phone does not lock.'),
    'shareImage': ('Image à partager', 'Image to share'),
    'shareImageTitle': ('Image du verset', 'Verse image'),
    'shareImageAction': ('Partager l’image', 'Share the image'),
    'imageColors': ('Couleurs de l’image', 'Image colours'),
    'imageThemeNavy': ('Bleu nuit', 'Midnight blue'),
    'imageThemeCream': ('Crème', 'Cream'),
    'imageThemeHoney': ('Miel', 'Honey'),
    'imageThemeDawn': ('Aurore', 'Dawn'),
    'imageThemeSunset': ('Coucher de soleil', 'Sunset'),
    'imageThemeTerracotta': ('Terre cuite', 'Terracotta'),
    'imageThemeBurgundy': ('Bordeaux', 'Burgundy'),
    'imageThemeCacao': ('Cacao', 'Cocoa'),
    'imageFormat': ('Format', 'Format'),
    'imageFormatPortrait': ('Portrait', 'Portrait'),
    'imageFormatSquare': ('Carré', 'Square'),
    'imageFormatStory': ('Story', 'Story'),
    'imageFormatHint': ('{width} × {height} pixels', '{width} × {height} pixels'),
    'imageFont': ('Écriture', 'Lettering'),
    'imageFontClassic': ('Classique', 'Classic'),
    'imageFontModern': ('Moderne', 'Modern'),
    'imageFontScript': ('Manuscrite', 'Handwritten'),
    'imageFontCalligraphy': ('Calligraphie', 'Calligraphy'),
    'toneFollow': ('Toujours suivre la suggestion', 'Always follow the suggestion'),
    'toneFollowHint': ('Chaque passage s’ouvre dans ses couleurs suggérées ; vos couleurs choisies servent quand il n’y a pas de suggestion.',
                       'Each passage opens in its suggested colours; your chosen colours are used when there is no suggestion.'),
    'toneAutoAi': ('L’avis de l’IA est demandé automatiquement, car les questions rédigées par IA sont activées (réglable dans les Réglages).',
                   'AI is asked automatically, because AI-written questions are turned on (can be changed in Settings).'),
    'aiToneAutoSetting': ('Couleurs d’image suggérées par l’IA', 'AI-suggested image colours'),
    'aiToneAutoHint': ('À l’ouverture d’une image à partager, demander tout seul l’avis de l’IA sur le ton du passage. '
                       'Désactivé : seulement sur demande (bouton « Demander à l’IA »).',
                       'When opening a verse image, ask AI about the passage’s tone automatically. '
                       'Off: only when you tap “Ask AI”.'),
    'tonePeace': ('paix', 'peace'),
    'toneLove': ('amour', 'love'),
    'toneHope': ('espérance', 'hope'),
    'toneJoy': ('joie', 'joy'),
    'toneMajesty': ('majesté', 'majesty'),
    'toneStrength': ('force', 'strength'),
    'toneWarning': ('avertissement', 'warning'),
    'toneWisdom': ('sagesse', 'wisdom'),
    'toneLament': ('épreuve', 'trial'),
    'toneZeal': ('zèle', 'zeal'),
    'toneSuggestion': ('Suggéré pour ce passage ({tone}) : {theme}', 'Suggested for this passage ({tone}): {theme}'),
    'toneSuggestionAi': ('Suggéré par l’IA ({tone}) : {theme}', 'Suggested by AI ({tone}): {theme}'),
    'toneNone': ('Pas de suggestion pour ce passage : choisissez librement.',
                 'No suggestion for this passage: choose freely.'),
    'toneApply': ('Appliquer', 'Apply'),
    'toneApplied': ('Appliqué', 'Applied'),
    'toneAskAi': ('Demander à l’IA', 'Ask AI'),
    'toneAskAiPrivacy': ('Envoie au serveur la référence du passage et un identifiant anonyme.',
                         'Sends the passage reference and an anonymous identifier to the server.'),
    'toneAiLeft': ('{count, plural, =1{Encore 1 suggestion IA aujourd’hui.} other{Encore {count} suggestions IA aujourd’hui.}}',
                   '{count, plural, =1{1 more AI suggestion today.} other{{count} more AI suggestions today.}}'),
    'toneAiQuota': ('Suggestions IA du jour épuisées. La suggestion hors ligne reste là ; revenez demain.',
                    'No AI suggestions left today. The offline suggestion stays; come back tomorrow.'),
    'toneAiUnavailable': ('La suggestion par l’IA n’est pas disponible pour le moment.',
                          'AI suggestions are not available right now.'),
    'toneAiOffline': ('Pas de connexion : la suggestion hors ligne reste disponible.',
                      'No connection: the offline suggestion is still available.'),
    'shareImageFailed': ('L’image n’a pas pu être créée.', 'The image could not be created.'),
    'shareImageLong': ('Passage long : seul le début figure sur l’image.', 'Long passage: only the beginning fits on the image.'),
    'backupReminderNever': ('Vos notes ne sont pas encore sauvegardées. Une sauvegarde permet de les retrouver si vous changez de téléphone.',
                            'Your notes are not backed up yet. A backup lets you find them again if you change phones.'),
    'backupReminderDays': ('Dernière sauvegarde de vos notes il y a {count, plural, =1{1 jour} other{{count} jours}}. Pensez à en faire une nouvelle.',
                           'Your notes were last backed up {count, plural, =1{1 day} other{{count} days}} ago. Consider making a new backup.'),
    'backupNow': ('Sauvegarder', 'Back up'),
    'later': ('Plus tard', 'Later'),
    'shareWhatsApp': ('WhatsApp', 'WhatsApp'),
    'shareOther': ('Autre application (e-mail, SMS…)', 'Another app (email, SMS…)'),
    'copyText': ('Copier le texte', 'Copy the text'),
    'whatsappFailed': ('WhatsApp n’a pas pu s’ouvrir : choisissez une autre application.',
                       'WhatsApp could not be opened: choose another app.'),
    'noteQuiz': ('Tester ces passages', 'Test these passages'),
    'noteQuizTooFew': ('Ces passages sont trop courts pour un quiz.', 'These passages are too short for a quiz.'),
    'addPassageHint': ('Ex. : Jean 3:16-18, Ps 23, 1 Co 13', 'E.g. John 3:16-18, Ps 23, 1 Cor 13'),
    'addPassageInvalid': ('Référence non reconnue. Écrivez le livre, le chapitre puis les versets : Jean 3:16-18.',
                          'Reference not recognised. Write the book, chapter, then verses: John 3:16-18.'),
    'addPassageAdd': ('Ajouter', 'Add'),
    'addPassageNumbering': ('Ce passage est numéroté autrement selon les Bibles. D’où viennent ces numéros ?',
                            'This passage is numbered differently in some Bibles. Where do these numbers come from?'),
    'addPassagePrinted': ('Ma Bible imprimée (Segond)', 'My printed Bible (Segond)'),
    'addPassageApp': ('L’application', 'The app'),
    'addToNote': ('Ajouter à une note', 'Add to a note'),
    'addToNoteTitle': ('Ajouter {ref} à…', 'Add {ref} to…'),
    'addedToNote': ('Ajouté à « {title} »', 'Added to “{title}”'),
    'alreadyInNote': ('Déjà dans « {title} »', 'Already in “{title}”'),
    'open': ('Ouvrir', 'Open'),
    'inYourNotes': ('Dans vos notes', 'In your notes'),
    'notesBackup': ('Sauvegarder mes notes', 'Back up my notes'),
    'notesRestore': ('Restaurer une sauvegarde', 'Restore a backup'),
    'notesBackupHint': ('Vos notes restent sur ce téléphone. Sauvegardez-les de temps en temps (Drive, e-mail…) pour les retrouver sur un autre appareil.',
                        'Your notes stay on this phone. Back them up from time to time (Drive, email…) to find them on another device.'),
    'notesBackupEmpty': ('Aucune note à sauvegarder.', 'No notes to back up.'),
    'notesRestoreAdded': ('{count, plural, =0{aucune nouvelle note} =1{1 nouvelle note} other{{count} nouvelles notes}}',
                          '{count, plural, =0{no new notes} =1{1 new note} other{{count} new notes}}'),
    'notesRestoreUpdated': ('{count, plural, =0{aucune mise à jour} =1{1 mise à jour} other{{count} mises à jour}}',
                            '{count, plural, =0{no updates} =1{1 update} other{{count} updates}}'),
    'notesRestoreDone': ('Restauration terminée : {result}.', 'Restore complete: {result}.'),
    'notesRestoreInvalid': ('Ce fichier n’est pas une sauvegarde de notes du Quiz Biblique.',
                            'This file is not a Bible Quiz notes backup.'),
    'notesRestoreNewer': ('Cette sauvegarde vient d’une version plus récente : mettez l’application à jour.',
                          'This backup comes from a newer version: update the app.'),
    'notesRestoreError': ('Le fichier n’a pas pu être lu.', 'The file could not be read.'),
    # Bilan d'un parcours
    'pathReviewTitle': ('Bilan du parcours', 'Path review'),
    'pathReviewSubtitle': ('{count, plural, =1{1 question tirée} other{{count} questions tirées}} de toutes les leçons du parcours',
                           '{count, plural, =1{1 question} other{{count} questions}} from every lesson in the path'),
    'pathReviewHint': ('Idéal une fois les leçons terminées', 'Best once you have finished the lessons'),
    'pathReviewAction': ('Faire le bilan du parcours', 'Take the path review'),
    'nextPath': ('Parcours suivant', 'Next path'),
    'next': ('Suivant', 'Next'),
    'seeResult': ('Voir le résultat', 'See the result'),
    'quitTitle': ('Quitter ?', 'Leave?'),
    'quitBody': ('Vos réponses à cette série ne seront pas enregistrées.', 'Your answers in this round will not be saved.'),
    'quit': ('Quitter', 'Leave'),
    'stay': ('Continuer', 'Stay'),
    # Résultat
    'resultScore': ('{score} / {total}', '{score} / {total}'),
    'resultPerfect': ('Parfait ! Vous avez tout compris.', 'Perfect! You understood everything.'),
    'resultGood': ('Très bien ! Il reste un ou deux points à revoir.', 'Very good! Just one or two points to review.'),
    'resultFair': ('C’est un début. Relire le passage aide beaucoup.', 'A good start. Reading the passage again helps a lot.'),
    'resultLow': ('Pas de souci : relisez le passage, puis réessayez.', 'No worries: read the passage again, then try again.'),
    'takeawayTitle': ('À retenir', 'Key point'),
    'keyVerseTitle': ('Verset clé', 'Key verse'),
    'missedTitle': ('À revoir', 'To review'),
    'missedHint': ('Ces questions reviendront dans vos révisions.', 'These questions will come back in your reviews.'),
    'rereadPassage': ('Relire le passage', 'Read the passage again'),
    'retryQuiz': ('Refaire les questions', 'Retake the questions'),
    'nextLesson': ('Leçon suivante', 'Next lesson'),
    'finish': ('Terminer', 'Finish'),
    'reviewEmpty': ('Rien à revoir aujourd’hui. Les questions ratées reviennent ici le lendemain.',
                    'Nothing to review today. Missed questions come back here the next day.'),
    # Livres
    'bookAuthor': ('Auteur', 'Author'),
    'bookPeriod': ('Époque', 'Period'),
    'bookThemes': ('Thèmes', 'Themes'),
    'bookChapters': ('{count, plural, =1{1 chapitre} other{{count} chapitres}}',
                     '{count, plural, =1{1 chapter} other{{count} chapters}}'),
    'readBook': ('Lire le livre', 'Read the book'),
    'bookQuiz': ('Quiz ({count})', 'Quiz ({count})'),
    'bookInfo': ('Fiche du livre', 'About this book'),
    # Bible
    'chooseBook': ('Choisir un livre', 'Choose a book'),
    'chooseChapter': ('{book} : choisir un chapitre', '{book}: choose a chapter'),
    'chapterTitle': ('{book} {chapter}', '{book} {chapter}'),
    # Courts : les deux boutons se partagent la largeur d'un téléphone (« Chapitre précéd… » était coupé).
    'previousChapter': ('Précédent', 'Previous'),
    'nextChapter': ('Suivant', 'Next'),
    'textSize': ('Taille du texte', 'Text size'),
    # Recherche
    'searchTitle': ('Rechercher', 'Search'),
    'searchHint': ('Mots, "expression exacte" ou référence', 'Words, "exact phrase" or reference'),
    'searchClear': ('Effacer', 'Clear'),
    'searchResults': ('{count, plural, =0{Aucun verset} =1{1 verset} other{{count} versets}}',
                      '{count, plural, =0{No verses} =1{1 verse} other{{count} verses}}'),
    'searchResultsFiltered': ('{shown} sur {total} versets', '{shown} of {total} verses'),
    'searchNoResult': ('Aucun verset ne contient tous ces mots. Essayez moins de mots, ou désactivez « Mots entiers ».',
                       'No verse contains all these words. Try fewer words, or turn off “Whole words”.'),
    'searchAll': ('Toute la Bible', 'Whole Bible'),
    'searchOld': ('Ancien Testament', 'Old Testament'),
    'searchNew': ('Nouveau Testament', 'New Testament'),
    'searchBook': ('Livre…', 'Book…'),
    'searchAllBooks': ('Tous les livres', 'All books'),
    'searchWholeWords': ('Mots entiers', 'Whole words'),
    'searchIn': ('Chercher dans : {name}', 'Search in: {name}'),
    'searchGoTo': ('Aller à {ref}', 'Go to {ref}'),
    'searchRecent': ('Recherches récentes', 'Recent searches'),
    'searchClearRecent': ('Tout effacer', 'Clear all'),
    'searchTipsTitle': ('Comment chercher', 'How to search'),
    'searchTipWords': ('Plusieurs mots : les versets qui les contiennent tous, dans n’importe quel ordre.',
                       'Several words: verses containing all of them, in any order.'),
    'searchTipPhrase': ('Entre guillemets : l’expression exacte, ponctuation comprise ou non.',
                        'In quotes: the exact phrase, with or without punctuation.'),
    'searchTipExclude': ('Un tiret devant un mot l’exclut.', 'A dash before a word excludes it.'),
    'searchTipAccents': ('Accents et majuscules ne comptent pas ; un mot trouve aussi les mots qui commencent par lui (pardon → pardonne).',
                         'Accents and capitals do not matter; a word also finds words starting with it (forgive → forgiveness).'),
    'searchTipRef': ('Une référence ouvre directement le passage.', 'A reference opens the passage directly.'),
    'searchExampleWords': ('berger brebis', 'shepherd sheep'),
    'searchExamplePhrase': ('"que la lumière soit"', '"let there be light"'),
    'searchExampleExclude': ('berger -loup', 'shepherd -wolf'),
    'searchExampleRef': ('Jean 3:16', 'John 3:16'),
    'searchPreparing': ('Préparation de la recherche…', 'Preparing search…'),
    'searchMoreResults': ('Affiner la recherche pour voir les autres versets ({count, plural, =1{1 de plus} other{{count} de plus}}).',
                          'Refine the search to see the other verses ({count, plural, =1{1 more} other{{count} more}}).'),
    # Progrès
    'progressTitle': ('Vos progrès', 'Your progress'),
    'statLessons': ('Leçons terminées', 'Lessons completed'),
    'statAnswered': ('Réponses données', 'Answers given'),
    'statAccuracy': ('Bonnes réponses', 'Correct answers'),
    'statMastered': ('Questions acquises', 'Questions mastered'),
    'statStreak': ('Série en cours', 'Current streak'),
    'statBestStreak': ('Meilleure série', 'Best streak'),
    'daysShort': ('{count, plural, =1{1 jour} other{{count} jours}}', '{count, plural, =1{1 day} other{{count} days}}'),
    'favoritesTitle': ('Versets mis de côté', 'Saved verses'),
    'favoritesEmpty': ('Touchez un verset dans la Bible pour le mettre de côté.', 'Tap a verse in the Bible to save it.'),
    'pathsProgressTitle': ('Par parcours', 'By path'),
    # Réglages
    'language': ('Langue', 'Language'),
    'languageSystem': ('Celle du téléphone', 'Phone language'),
    'themeTitle': ('Thème', 'Theme'),
    'themeSystem': ('Celui du téléphone', 'Phone setting'),
    'themeLight': ('Clair', 'Light'),
    'themeDark': ('Sombre', 'Dark'),
    'parallelSetting': ('Lecture bilingue', 'Bilingual reading'),
    'parallelSettingHint': ('Affiche sous chaque verset l’autre traduction (KJV ou Segond).',
                            'Shows the other translation (Segond or KJV) under each verse.'),
    'textSizePreview': ('Au commencement, Dieu créa les cieux et la terre.', 'In the beginning God created the heaven and the earth.'),
    'aboutTitle': ('À propos', 'About'),
    'aboutTexts': ('Textes bibliques : Louis Segond 1910 et King James Version 1769, tous deux dans le domaine public.',
                   'Bible texts: Louis Segond 1910 and King James Version 1769, both in the public domain.'),
    'aboutContent': ('Les questions s’en tiennent à ce que dit le texte, sans prendre parti entre les Églises. Chaque réponse renvoie au verset qui la justifie.',
                     'The questions stick to what the text says, without taking sides between churches. Each answer points to the verse that supports it.'),
    'aboutVersion': ('Version {version}', 'Version {version}'),
    'resetProgress': ('Effacer ma progression', 'Erase my progress'),
    'resetProgressBody': ('Leçons terminées, révisions, série et chapitres lus seront effacés. Vos versets mis de côté et vos réglages sont conservés. Cette action est définitive.',
                          'Completed lessons, reviews, streak and chapters read will be erased. Your saved verses and settings are kept. This cannot be undone.'),
    'resetDone': ('Progression effacée', 'Progress erased'),
    # Quiz sur mes lectures
    'readingQuizTitle': ('Quiz sur mes lectures', 'Quiz on my reading'),
    'readingQuizSubtitle': ('Un quiz sur le ou les livres que vous avez lus', 'A quiz on the book or books you have read'),
    'readingQuizIntro': ('Choisissez un ou plusieurs livres. Les questions relues viennent d’abord ; d’autres, tirées du texte même, complètent le quiz.',
                         'Choose one or more books. Reviewed questions come first; others, drawn from the text itself, complete the quiz.'),
    'readingQuizBooks': ('Livres du quiz', 'Books in the quiz'),
    'selectMyReading': ('Mes lectures', 'My reading'),
    'selectNone': ('Aucun', 'None'),
    'genreLaw': ('Pentateuque', 'Pentateuch'),
    'genreHistory': ('Livres historiques', 'Historical books'),
    'genrePoetry': ('Poétiques', 'Poetry'),
    'genreProphets': ('Prophètes', 'Prophets'),
    'genreGospels': ('Évangiles', 'Gospels'),
    'genreActs': ('Actes', 'Acts'),
    'genreEpistles': ('Épîtres', 'Epistles'),
    'genreApocalyptic': ('Apocalypse', 'Revelation'),
    'chaptersReadOf': ('{done} / {total} chapitres lus', '{done} / {total} chapters read'),
    'scopeRead': ('Chapitres lus', 'Chapters read'),
    'scopeWhole': ('Livres entiers', 'Whole books'),
    'scopeReadHint': ('Les questions portent seulement sur les chapitres que vous avez lus.',
                      'Questions cover only the chapters you have read.'),
    'scopeWholeHint': ('Les questions portent sur l’ensemble des livres choisis.', 'Questions cover the whole of the chosen books.'),
    'questionCountLabel': ('Nombre de questions', 'Number of questions'),
    'startReadingQuiz': ('{count, plural, =1{Commencer · 1 livre} other{Commencer · {count} livres}}',
                         '{count, plural, =1{Start · 1 book} other{Start · {count} books}}'),
    'readingQuizPickOne': ('Choisissez au moins un livre.', 'Choose at least one book.'),
    'readingQuizTooFew': ('Pas assez de matière pour un quiz : ajoutez des chapitres, ou choisissez « Livres entiers ».',
                          'Not enough material for a quiz: add chapters, or choose “Whole books”.'),
    'readingQuizNamed': ('Quiz : {name}', 'Quiz: {name}'),
    'readingQuizBooksCount': ('{count, plural, =1{1 livre} other{{count} livres}}', '{count, plural, =1{1 book} other{{count} books}}'),
    'fromTheText': ('Tiré du texte', 'From the text'),
    # Questions de compréhension rédigées par IA (banque du serveur)
    'aiUnreviewed': ('Rédigé par IA · non relu', 'Written by AI · not reviewed'),
    'aiReviewed': ('Rédigé par IA · relu', 'Written by AI · reviewed'),
    'aiUnreviewedHint': ('Cette question a été rédigée par une IA et vérifiée automatiquement sur le texte, '
                         'mais personne ne l’a encore relue. Le verset fait foi.',
                         'This question was written by an AI and checked automatically against the text, '
                         'but nobody has reviewed it yet. The verse is what counts.'),
    'aiReport': ('Signaler cette question', 'Report this question'),
    'aiReportTitle': ('Qu’est-ce qui ne va pas ?', 'What is wrong?'),
    'aiReportWrong': ('La réponse donnée est fausse', 'The given answer is wrong'),
    'aiReportSeveral': ('Plusieurs réponses sont justes', 'More than one answer is right'),
    'aiReportUnclear': ('La question n’est pas claire', 'The question is unclear'),
    'aiReportDoctrine': ('Elle prend parti sur une doctrine', 'It takes a doctrinal side'),
    'aiReportOther': ('Autre chose', 'Something else'),
    'aiReportNote': ('Précision (facultatif)', 'Details (optional)'),
    'aiReportSend': ('Envoyer', 'Send'),
    'aiReportThanks': ('Merci : la question sera relue.', 'Thank you: the question will be reviewed.'),
    'aiReportWithdrawn': ('Merci : la question a été retirée.', 'Thank you: the question has been withdrawn.'),
    'aiReportOffline': ('Signalement impossible sans connexion. Réessayez plus tard.',
                        'Cannot report without a connection. Try again later.'),
    'aiCardTitle': ('Questions de compréhension', 'Comprehension questions'),
    'aiCardIntro': ('Pour les chapitres sans questions relues, le quiz complète avec des mots à retrouver. '
                    'Une IA peut rédiger à la place de vraies questions de compréhension, vérifiées sur le texte.',
                    'For chapters without reviewed questions, the quiz fills in with missing-word questions. '
                    'An AI can write real comprehension questions instead, checked against the text.'),
    'aiCardPrivacy': ('Il faut une connexion. L’application envoie au serveur les chapitres choisis et un '
                      'identifiant anonyme de cette installation, rien d’autre. Les questions reçues restent '
                      'ensuite disponibles hors ligne.',
                      'A connection is needed. The app sends the server the chosen chapters and an anonymous '
                      'identifier of this installation, nothing else. Questions received then stay available offline.'),
    'aiEnable': ('Activer', 'Turn on'),
    'aiSetting': ('Questions rédigées par IA', 'Questions written by AI'),
    'aiSettingHint': ('Quiz sur mes lectures : de vraies questions de compréhension pour les chapitres choisis. '
                      'Demande une connexion ; envoie les chapitres et un identifiant anonyme.',
                      'Quiz on my reading: real comprehension questions for the chosen chapters. '
                      'Needs a connection; sends the chapters and an anonymous identifier.'),
    'aiChecking': ('Recherche des questions disponibles…', 'Looking for available questions…'),
    'aiOffline': ('Hors connexion : le quiz utilise les questions déjà reçues.',
                  'Offline: the quiz uses the questions already received.'),
    'aiUnavailable': ('Les questions rédigées par IA ne sont pas disponibles pour le moment.',
                      'Questions written by AI are not available at the moment.'),
    'aiCoverage': ('Chapitres avec des questions de compréhension : {done} sur {total}.',
                   'Chapters with comprehension questions: {done} of {total}.'),
    'aiPreparing': ('{count, plural, =1{1 chapitre en préparation} other{{count} chapitres en préparation}} '
                    '(une à deux minutes chacun). Vous pouvez commencer le quiz : ils serviront la prochaine fois.',
                    '{count, plural, =1{1 chapter being prepared} other{{count} chapters being prepared}} '
                    '(one to two minutes each). You can start the quiz: they will be used next time.'),
    'aiAsk': ('{count, plural, =1{Demander 1 chapitre} other{Demander {count} chapitres}}',
              '{count, plural, =1{Ask for 1 chapter} other{Ask for {count} chapters}}'),
    'aiQuotaLeft': ('{count, plural, =0{Vous avez demandé tous vos chapitres du jour. Revenez demain.} '
                    '=1{Vous pouvez encore demander 1 chapitre aujourd’hui.} '
                    'other{Vous pouvez encore demander {count} chapitres aujourd’hui.}}',
                    '{count, plural, =0{You have asked for all your chapters for today. Come back tomorrow.} '
                    '=1{You can still ask for 1 chapter today.} '
                    'other{You can still ask for {count} chapters today.}}'),
    'aiServerQuota': ('Le service a atteint sa limite du jour. Revenez demain.',
                      'The service has reached its limit for today. Come back tomorrow.'),
    'aiAllCovered': ('Tous les chapitres choisis ont leurs questions.', 'All chosen chapters have their questions.'),
    'aiRequestFailed': ('La demande n’a pas abouti. Réessayez plus tard.', 'The request failed. Try again later.'),
    'markChapterRead': ('Marquer comme lu', 'Mark as read'),
    'chapterRead': ('Chapitre lu', 'Chapter read'),
    'markBookRead': ('Marquer tout le livre comme lu', 'Mark the whole book as read'),
    'unmarkBookRead': ('Retirer « lu » pour ce livre', 'Clear “read” for this book'),
    'quizOnThisBook': ('Quiz sur ce livre', 'Quiz on this book'),
    'chaptersReadTotal': ('{count, plural, =0{Aucun chapitre lu} =1{1 chapitre lu} other{{count} chapitres lus}}',
                          '{count, plural, =0{No chapter read} =1{1 chapter read} other{{count} chapters read}}'),
    'testThisChapter': ('Tester ce chapitre', 'Test this chapter'),
    'chapterQuizTooFew': ('Ce chapitre est trop court pour un quiz. Essayez un quiz sur le livre entier.',
                          'This chapter is too short for a quiz. Try a quiz on the whole book.'),
    'bibleReadingTitle': ('Ma lecture de la Bible', 'My Bible reading'),
    'bibleReadingTotal': ('{done, plural, =0{Aucun chapitre lu sur {total}} =1{1 chapitre lu sur {total}} other{{done} chapitres lus sur {total}}}',
                          '{done, plural, =0{No chapter read out of {total}} =1{1 chapter read out of {total}} other{{done} chapters read out of {total}}}'),
    'bibleReadingHint': ('Touchez un livre pour voir ses chapitres.', 'Tap a book to see its chapters.'),
    'bookReadSemantics': ('{name} : {done} chapitres lus sur {total}', '{name}: {done} of {total} chapters read'),
    'booksStarted': ('{count, plural, =0{Aucun livre commencé} =1{1 livre commencé} other{{count} livres commencés}}',
                     '{count, plural, =0{No book started} =1{1 book started} other{{count} books started}}'),
    'booksFinished': ('{count, plural, =0{aucun terminé} =1{1 terminé} other{{count} terminés}}',
                      '{count, plural, =0{none finished} =1{1 finished} other{{count} finished}}'),
}


# Jeu en ligne : textes dans des fichiers à part (même format), fusionnés ici.
import sys as _sys  # noqa: E402
_sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from arb_online import ONLINE  # noqa: E402
from arb_tournament import TOURNAMENT  # noqa: E402

for _extra in (ONLINE, TOURNAMENT):
    _dup = set(_extra) & set(S)
    if _dup:
        raise SystemExit(f'Clés en double : {sorted(_dup)}')
    S.update(_extra)

INT_PLACEHOLDERS = {
    'count', 'done', 'total', 'score', 'index', 'chapter', 'shown',
    'n', 'max', 'min', 'seconds', 'minutes', 'points', 'round', 'rank', 'players', 'available', 'need', 'played', 'won',
}


def placeholders(text):
    names = []
    for m in re.finditer(r'\{([A-Za-z]\w*)(?:\}|,\s*plural)', text):
        if m.group(1) not in names and m.group(1) not in ('other',):
            names.append(m.group(1))
    # Dans un pluriel, les {count} intérieurs ne sont pas de nouveaux paramètres.
    return names


# ── Pluriels français : le cas « =0 » ─────────────────────────────────────
# En français, 0 tombe dans la catégorie « one » comme 1 : sans « =0 »,
# « {count, plural, =1{1 question} …} » afficherait « 1 question » pour zéro.
# Copie de sunday_jobs/docs/fr_pluriel_zero.py (dépôt de travail).
_UN = re.compile(r'(?<![\d{])1(?![\d}])')


def _branches(body):
    """[(clé, texte, début, fin)] des branches de premier niveau d'un corps « plural »."""
    out, i = [], 0
    while True:
        m = re.compile(r'\s*(=\d+|zero|one|two|few|many|other)\s*\{').match(body, i)
        if not m:
            return out
        depth, k = 1, m.end()
        while depth:
            depth += {'{': 1, '}': -1}.get(body[k], 0)
            k += 1
        out.append((m.group(1), body[m.end():k - 1], i, k))
        i = k


def ajoute_zero(message):
    """Le message, avec « =0 » ajouté à chaque pluriel français qui en a besoin."""
    out, i = [], 0
    pat = re.compile(r'\{(\w+),\s*plural,')
    while True:
        m = pat.search(message, i)
        if not m:
            out.append(message[i:])
            return ''.join(out)
        # Fin du bloc pluriel (accolades équilibrées).
        depth, k = 1, m.start() + 1
        while depth:
            depth += {'{': 1, '}': -1}.get(message[k], 0)
            k += 1
        body = message[m.end():k - 1]
        branches = {key: text for key, text, _a, _b in _branches(body)}
        un = branches.get('=1', branches.get('one'))
        if un is not None and '=0' not in branches and 'zero' not in branches and _UN.search(un):
            zero = _UN.sub('0', un)
            zero = re.sub(r"\b([dlj])[’'](?=0)", lambda x: {'d': 'de ', 'l': 'le ', 'j': 'je '}[x.group(1)], zero)
            body = ' =0{%s}%s' % (zero, body if body.startswith(' ') else ' ' + body.lstrip())
            body = body.replace('  ', ' ', 1)
        out.append(message[i:m.end()] + ajoute_zero(body) + '}')
        i = k


def build(index):
    arb = {'@@locale': ('fr', 'en')[index]}
    for key, pair in S.items():
        text = ajoute_zero(pair[index]) if index == 0 else pair[index]
        arb[key] = text
        ph = placeholders(pair[0])
        if ph:
            arb[f'@{key}'] = {'placeholders': {
                p: {'type': 'int'} if p in INT_PLACEHOLDERS else {'type': 'String'}
                for p in ph}}
    return arb


def main():
    out = pathlib.Path(__file__).resolve().parent.parent / 'lib' / 'l10n'
    out.mkdir(parents=True, exist_ok=True)
    for i, lang in enumerate(('fr', 'en')):
        (out / f'app_{lang}.arb').write_text(json.dumps(build(i), ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    for key, (fr, en) in S.items():
        if placeholders(fr) != placeholders(en) and set(placeholders(fr)) != set(placeholders(en)):
            raise SystemExit(f'Paramètres différents pour {key}')
    print(f'{len(S)} textes écrits dans {out}')


if __name__ == '__main__':
    main()
