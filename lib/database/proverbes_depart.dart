// Proverbes fournis au premier lancement de l'application.
// Source : recueil « 30 proverbes africains — pays d'origine, traditions et
// significations » (32 proverbes).
//
// La colonne `langue` contient l'origine la plus précise donnée par le recueil :
// l'ethnie/langue quand elle est indiquée (Baoulé, Bambara, Gouro, Bété, Dida,
// Attié), sinon le pays (Côte d'Ivoire, Ghana, Nigeria, Kenya, Soudan, Ouganda).

const List<Map<String, String>> proverbesDepart = [
  {
    'texte': 'Une bouteille transparente ne peut pas dissimuler la saleté.',
    'langue': 'Baoulé',
    'signification': 'Ce qui est caché finit par se voir : les actes et les intentions laissent des traces.',
  },
  {
    'texte': 'Les larmes ne se voient pas sous la pluie.',
    'langue': 'Bambara',
    'signification': 'Une personne peut souffrir sans que les autres remarquent sa peine.',
  },
  {
    'texte': 'L’homme n’a pas de crinière, mais on le prend par la parole.',
    'langue': 'Gouro',
    'signification': 'La parole engage une personne ; sa valeur se mesure aussi à ce qu’elle promet et accomplit.',
  },
  {
    'texte': 'L’arbre ne mange pas son propre fruit.',
    'langue': 'Gouro',
    'signification': 'Ce que l’on produit ou possède peut aussi servir aux autres, pas seulement à soi-même.',
  },
  {
    'texte': 'Faire attention et bien se protéger permet de vivre plus longtemps.',
    'langue': 'Bété',
    'signification': 'La prudence et l’anticipation aident à éviter des difficultés.',
  },
  {
    'texte': 'Quand on se dit brave, on n’arrache pas les poils d’un lion mort.',
    'langue': 'Côte d’Ivoire',
    'signification': 'Le vrai courage consiste à affronter une difficulté réelle, pas à se vanter après le danger.',
  },
  {
    'texte': 'On ne donne pas un coup sur la tête de celui qui a votre doigt dans sa bouche.',
    'langue': 'Côte d’Ivoire',
    'signification': 'Il ne faut pas nuire à celui dont on dépend ou qui nous aide.',
  },
  {
    'texte': 'Chasse pour te nourrir, mais ne tue pas par plaisir.',
    'langue': 'Côte d’Ivoire',
    'signification': 'Il faut satisfaire ses besoins sans agir avec cruauté ni excès.',
  },
  {
    'texte': 'Si ton enfant ne te parle plus, c’est qu’on a dit la veille du mal de toi.',
    'langue': 'Dida',
    'signification': 'Les paroles de l’entourage peuvent fragiliser une relation familiale ; le dialogue est essentiel.',
  },
  {
    'texte': 'Il ne faut pas s’effrayer d’un python à cause de sa longueur.',
    'langue': 'Bété',
    'signification': 'Une difficulté impressionnante n’est pas forcément insurmontable.',
  },
  {
    'texte': 'La mère, pour ses enfants, est un remède contre tous les maux.',
    'langue': 'Dida',
    'signification': 'Le proverbe souligne le rôle protecteur et réconfortant de la mère.',
  },
  {
    'texte': 'Dans le cœur où la haine s’est installée, l’amour ne trouve pas de place.',
    'langue': 'Attié',
    'signification': 'La rancune empêche de construire une relation affectueuse et apaisée.',
  },
  {
    'texte': 'À la sueur de ton visage tu gagneras ton pain.',
    'langue': 'Baoulé',
    'signification': 'Les résultats durables demandent du travail et de la persévérance.',
  },
  {
    'texte': 'Dans de vieilles marmites, on fait les meilleures sauces.',
    'langue': 'Côte d’Ivoire',
    'signification': 'L’expérience et le savoir-faire acquis avec le temps ont une grande valeur.',
  },
  {
    'texte': 'Un enfant ne s’épanouit pas lorsque ceux qui l’élèvent sont absents.',
    'langue': 'Ghana',
    'signification': 'Les enfants ont besoin de présence, d’attention et d’accompagnement pour grandir.',
  },
  {
    'texte': 'Manger seul, c’est comme mourir seul.',
    'langue': 'Ghana',
    'signification': 'Partager un repas symbolise le lien social et le refus de l’isolement.',
  },
  {
    'texte': 'Celui qui veut grimper à un arbre commence par le bas, pas par le sommet.',
    'langue': 'Ghana',
    'signification': 'Toute ambition demande de commencer par les bases.',
  },
  {
    'texte': 'Le plus pauvre n’est pas celui qui manque d’argent, mais celui qui manque de proches.',
    'langue': 'Ghana',
    'signification': 'Les relations sincères peuvent être une richesse plus importante que l’argent.',
  },
  {
    'texte': 'La bravoure ne se prouve pas par les paroles, mais par les actes.',
    'langue': 'Ghana',
    'signification': 'Le courage se démontre dans les choix et les comportements, pas dans les déclarations.',
  },
  {
    'texte': 'L’être humain est le meilleur remède pour l’être humain.',
    'langue': 'Nigeria',
    'signification': 'L’entraide et la présence des autres peuvent nous aider à traverser les épreuves.',
  },
  {
    'texte': 'Écoute l’autre version avant de prendre une décision.',
    'langue': 'Nigeria',
    'signification': 'Il faut entendre plusieurs points de vue avant de juger.',
  },
  {
    'texte': 'Parler n’est pas agir.',
    'langue': 'Nigeria',
    'signification': 'Les promesses ne remplacent pas les actes concrets.',
  },
  {
    'texte': 'Les défauts sont comme des montagnes : chacun se tient au sommet de la sienne et parle de celles des autres.',
    'langue': 'Nigeria',
    'signification': 'On remarque facilement les défauts des autres et on oublie souvent les siens.',
  },
  {
    'texte': 'Un lion ne rugit pas lorsqu’il chasse.',
    'langue': 'Nigeria',
    'signification': 'L’efficacité n’a pas toujours besoin de bruit ou de démonstration.',
  },
  {
    'texte': 'Une tâche que l’on s’est fixée n’est jamais impossible.',
    'langue': 'Kenya',
    'signification': 'La détermination aide à avancer malgré les obstacles.',
  },
  {
    'texte': 'La méchanceté est un lion qui bondit d’abord sur son propre maître.',
    'langue': 'Kenya',
    'signification': 'La malveillance finit souvent par nuire à celui qui la pratique.',
  },
  {
    'texte': 'Pour découvrir qu’un aliment est mauvais, il faut le goûter.',
    'langue': 'Kenya',
    'signification': 'Certaines vérités ne se comprennent qu’en faisant soi-même l’expérience.',
  },
  {
    'texte': 'Celui qui marche lentement arrive loin.',
    'langue': 'Kenya',
    'signification': 'La régularité et la constance peuvent mener plus loin que la précipitation.',
  },
  {
    'texte': 'Un grand fauteuil ne fait pas un roi.',
    'langue': 'Soudan',
    'signification': 'Le titre ou la position ne suffisent pas : il faut aussi avoir les qualités qui vont avec.',
  },
  {
    'texte': 'Le plus beau discours est l’action.',
    'langue': 'Soudan',
    'signification': 'Les gestes ont davantage de poids que les beaux discours.',
  },
  {
    'texte': 'La meilleure période pour planter un arbre était il y a vingt ans ; la deuxième meilleure, c’est maintenant.',
    'langue': 'Ouganda',
    'signification': 'Même si l’on a commencé tard, il vaut mieux agir maintenant que renoncer.',
  },
  {
    'texte': 'Une porte qui laisse entrer aussi bien le bien que le mal est une mauvaise porte.',
    'langue': 'Ouganda',
    'signification': 'Il faut savoir poser des limites et ne pas tout accepter.',
  },
];