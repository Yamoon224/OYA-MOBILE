/// Every text shown by the app. French only for now.
abstract final class S {
  static const appName = 'OYA Réservation';
  static const search = 'Rechercher';
  static const favorites = 'Favoris';
  static const myFavorites = 'Mes favoris';
  static const toggleTheme = 'Changer de thème';
  static const heroTitle = 'Réservez en moins de deux minutes';
  static const heroText = 'Choisissez une date, puis votre créneau.';
  static const searchExpand = 'Lieu, type et date';
  static const searchCollapse = 'Masquer les critères';
  static const searchTitle = 'Trouvez votre espace';
  static const searchText = 'Salles, bureaux, studios et appartements.';
  static const results = 'Résultats';
  static const categories = 'Parcourir par type';
  static const featured = 'À réserver dès maintenant';
  static const how = 'Comment ça marche';
  static const places = 'Nos établissements';
  static const faqTitle = 'Questions fréquentes';
  static const steps = [
    (
      'Choisissez',
      'Cherchez par établissement, type, date et nombre de personnes.',
    ),
    (
      'Réservez',
      'Sélectionnez votre créneau ou vos dates, puis validez le récapitulatif.',
    ),
    ('Venez', 'Réglez sur place, à votre arrivée.'),
  ];
  static const faq = [
    (
      'Faut-il payer en ligne ?',
      'Non. Vous réglez sur place, à votre arrivée.',
    ),
    (
      'Puis-je annuler ?',
      'Oui, gratuitement dans le délai indiqué sur la fiche de la ressource, depuis « Mes réservations ».',
    ),
    (
      'Quand ma réservation est-elle confirmée ?',
      'Immédiatement ou après validation par l’établissement, selon la ressource. La fiche le précise.',
    ),
  ];
  static const types = {
    'room': 'Salle',
    'office': 'Bureau',
    'studio': 'Studio',
    'apartment': 'Appartement',
  };
  static const perSlot = 'par créneau';
  static const perDay = 'par jour';
  static const capacity = 'Capacité';
  static const duration = 'Durée';
  static const minutes = 'minutes par créneau';
  static const byDay = 'Réservation à la journée';
  static const freeCancel = 'Annulation gratuite';
  static const confirmation = 'Confirmation';
  static const instant = 'Confirmation immédiate';
  static const onRequest = 'Sur demande';
  static const payment = 'Paiement sur place';
  static const noOnlinePayment =
      'Rien à payer en ligne : vous réglez sur place.';
  static const about = 'À propos';
  static const goodToKnow = 'Ce qu’il faut savoir';
  static const reviews = 'Avis';
  static const noReview = 'Aucun avis pour le moment.';
  static const reviewsCount = 'avis';
  static const allReviews = 'Voir tous les avis';
  static const outOfFive = 'sur 5';
  static const writeReview = 'Donner mon avis';
  static const editReview = 'Modifier mon avis';
  static const yourComment = 'Votre commentaire';
  static const reviewIsPublic =
      'Votre prénom, votre note et votre commentaire seront visibles de tous.';
  static const publishReview = 'Publier mon avis';
  static const deleteReview = 'Supprimer mon avis';
  static const reviewSaved = 'Merci, votre avis est publié.';
  static const reviewRemoved = 'Votre avis est supprimé.';
  static const reviewIncomplete =
      'Choisissez une note et écrivez au moins 10 caractères.';
  static const signInToReview = 'Connectez-vous pour donner votre avis.';
  static const stayBeforeReview =
      'Vous pourrez donner votre avis après une réservation de cette ressource.';
  static const confirmEmailToReview =
      'Confirmez votre adresse e-mail avant de donner votre avis.';
  static const book = 'Réserver';
  static const share = 'Partager';
  static const addFavorite = 'Enregistrer';
  static const inFavorites = 'Enregistré';
  static const noFavorite =
      'Vous n’avez pas encore de favori. Touchez le cœur d’une ressource pour la retrouver ici.';
  static const seePhotos = 'Voir les photos';
  static const close = 'Fermer';
  static const panorama = 'Vue à 360°';
  static const model = 'Vue en 3D';
  static const viewFailed = 'Cette vue ne peut pas être affichée.';
  static const home = 'Accueil';
  static const taxi = 'Taxi';
  static const bookingsTab = 'Réservations';
  static const taxiTitle = 'Taxi depuis ma position';
  static const taxiIntro =
      'Choisissez un taxi proche, il vient vous chercher là où vous êtes.';
  static const locate = 'Trouver les taxis près de moi';
  static const relocate = 'Actualiser ma position';
  static const locationOff = 'Activez la localisation du téléphone.';
  static const locationRefused =
      'Autorisez la localisation pour voir les taxis proches.';
  static const noTaxi = 'Aucun taxi disponible près de vous pour le moment.';
  static const chooseTaxi = 'Choisissez un taxi.';
  static const seats = 'places';
  static const livePosition = 'en direct';
  static const fare = 'Forfait';
  static const destination = 'Destination (hôtel, résidence)';
  static const pickupNote = 'Où vous trouver (facultatif)';
  static const taxiShare =
      'Votre nom, votre numéro et votre position sont transmis au chauffeur choisi.';
  static const requestTaxi = 'Appeler ce taxi';
  static const callDriver = 'Appeler';
  static const cancelRide = 'Annuler la course';
  static const anotherTaxi = 'Demander un autre taxi';
  static const rideStatus = {
    'requested': 'Le chauffeur est appelé…',
    'accepted': 'Votre chauffeur arrive',
    'completed': 'Course terminée',
    'declined': 'Le chauffeur ne peut pas venir',
    'cancelled': 'Course annulée',
    'expired': 'Le chauffeur n’a pas répondu',
  };
  static const myBookings = 'Mes réservations';
  static const profile = 'Profil';
  static const darkTheme = 'Thème sombre';
  static const retry = 'Réessayer';
  static const cancel = 'Annuler';
  static const offline = 'Connexion impossible. Vérifiez votre réseau.';
  static const offlineCopy =
      'Hors ligne : dernières réservations enregistrées sur cet appareil.';
  static const unexpected = 'Une erreur est survenue. Réessayez.';

  static const signIn = 'Se connecter';
  static const signOut = 'Se déconnecter';
  static const register = 'Créer un compte';
  static const name = 'Nom';
  static const email = 'Adresse e-mail';
  static const phone = 'Téléphone (facultatif)';
  static const password = 'Mot de passe';
  static const showPassword = 'Afficher le mot de passe';
  static const hidePassword = 'Masquer le mot de passe';
  static const passwordHint = '12 caractères minimum';
  static const twoFactorCode = 'Code à 6 chiffres (personnel uniquement)';
  static const forgotPassword = 'Mot de passe oublié ?';
  static const forgotText =
      'Indiquez votre adresse e-mail pour recevoir un lien de réinitialisation.';
  static const sendLink = 'Envoyer le lien';
  static const resetSent =
      'Si un compte existe, un lien a été envoyé à cette adresse.';
  static const marketing = 'Recevoir les actualités par e-mail';
  static const required = 'Champ obligatoire';

  static const hello = 'Bonjour';
  static const nextBooking = 'Votre prochaine réservation';
  static const searchByDate = 'Disponible le…';
  static const clearDate = 'Toutes les dates';
  static const noResource = 'Aucune ressource disponible.';
  static const people = 'personnes';
  static const establishment = 'Établissement';
  static const type = 'Type';
  static const all = 'Tous';
  static const photo = 'photo';
  static const manualConfirmation =
      'Votre demande sera confirmée par l’établissement.';
  static const addToCalendar = 'Ajouter à mon agenda';
  static const nearestSlots = 'Créneaux libres les plus proches';
  static const partySize = 'Nombre de personnes';
  static const chooseSlot = 'Choisissez un créneau';
  static const chooseDays = 'Choisir les dates';
  static const noSlot = 'Aucun créneau sur cette période.';
  static const full = 'Complet';
  static const previousWeek = 'Semaine précédente';
  static const nextWeek = 'Semaine suivante';
  static const summary = 'Récapitulatif';
  static const price = 'Prix';
  static const confirmBooking = 'Valider la demande';
  static const guestTitle = 'Réserver sans compte';
  static const guestHint =
      'Vos coordonnées servent uniquement à cette réservation.';
  static const guestSubmit = 'Réserver sans compte';
  static const guestPhone = 'Téléphone';
  static const orAccount = 'Ou utilisez un compte';
  static const guestKeep =
      'Un e-mail vous a été envoyé avec le lien pour retrouver ou annuler cette réservation.';
  static const guestList = 'Réservations sans compte';
  static const guestRetry = 'Réservations sans compte : réessayer';
  static const freeCancellation = 'Annulation libre jusqu’à';
  static const hoursBefore = 'h avant le début';
  static const verifyEmail = 'Confirmez votre adresse e-mail pour réserver.';
  static const resend = 'Renvoyer le lien';
  static const verified = 'J’ai confirmé mon adresse';
  static const slotTaken =
      'Ce créneau vient d’être réservé. Choisissez-en un autre.';

  static const upcoming = 'À venir';
  static const past = 'Passées';
  static const noBooking = 'Aucune réservation.';
  static const reschedule = 'Déplacer';
  static const cancelBooking = 'Annuler la réservation';
  static const cancelConfirm = 'Annuler cette réservation ?';
  static const keep = 'Garder';
  static const reference = 'Référence';

  static const notifications = 'Notifications';
  static const push = 'Notifications sur cet appareil';
  static const reminders = 'Rappels avant mes réservations';
  static const exportData = 'Exporter mes données';
  static const deleteAccount = 'Supprimer mon compte';
  static const deleteWarning =
      'Vos réservations à venir seront annulées et vos données anonymisées. Cette action est définitive.';
  static const save = 'Enregistrer';
  static const saved = 'Enregistré.';

  static const status = {
    'pending': 'En attente',
    'confirmed': 'Confirmée',
    'completed': 'Terminée',
    'no_show': 'Absence',
    'cancelled': 'Annulée',
    'rejected': 'Refusée',
    'expired': 'Expirée',
  };
}
