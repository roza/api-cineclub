"""Construit data/films.json à partir de outils/wikidata-brut.json.

wikidata-brut.json a été produit le 2026-10-05 en interrogeant :
- fr.wikipedia.org (image principale de chaque article, identifiant Wikidata) ;
- www.wikidata.org (date, durée, réalisation P57, scénario P58, musique P86,
  et date de décès P570 de chacune de ces personnes) ;
- commons.wikimedia.org (miniature de 400 px, licence, auteur de l'image).

N'ont été gardés que les films dont toutes les personnes de P57, P58 et
P86 sont mortes avant 1956 (domaine public en France en 2026 : 70 ans après
la mort du dernier auteur). Wikidata peut être incomplet : à vérifier avant
toute diffusion publique des films eux-mêmes. L'application, elle, n'affiche
que des informations factuelles et des images du domaine public.

Les titres, résumés et genres sont rédigés à la main ci-dessous.
"""
import json
from pathlib import Path

ICI = Path(__file__).parent

# qid : (titre, genres, résumé)
TEXTES = {
    'Q151895': ("Nosferatu le vampire", ['fantastique', 'horreur'],
        "L'agent immobilier Hutter part dans les Carpates vendre une maison au comte Orlok, "
        "qui s'installe ensuite à Wisborg en y apportant la peste. Adaptation non autorisée "
        "du Dracula de Bram Stoker."),
    'Q431093': ("L'Aurore", ['drame', 'romance'],
        "Séduit par une femme de la ville, un paysan projette de noyer son épouse. Sur le lac, "
        "il y renonce, et le couple se retrouve au cours d'une journée en ville."),
    'Q905932': ("Le Lys brisé", ['drame'],
        "Dans le quartier londonien de Limehouse, Lucy, battue par son père boxeur, trouve "
        "refuge auprès d'un jeune Chinois qui la recueille."),
    'Q232133': ("Les Deux Orphelines", ['drame', 'historique'],
        "À la veille de la Révolution, deux sœurs adoptives, Henriette et Louise, qui est "
        "aveugle, arrivent à Paris où elles sont séparées. D'après le mélodrame d'Adolphe "
        "d'Ennery et Eugène Cormon."),
    'Q2517806': ("Within Our Gates", ['drame'],
        "Sylvia Landry, jeune institutrice afro-américaine, part dans le Nord chercher de "
        "l'argent pour une école du Sud. Le plus ancien long métrage conservé d'un cinéaste "
        "afro-américain."),
    'Q3073138': ("Fièvre", ['drame'],
        "Dans un bar du port de Marseille, le retour d'un marin et de la femme qu'il ramène "
        "d'Orient ravive jalousies et violences."),
    'Q934068': ("La Coquille et le Clergyman", ['avant-garde'],
        "Un clergyman poursuit, de rêve en rêve, une femme et un officier. Sur un scénario "
        "d'Antonin Artaud, souvent présenté comme le premier film surréaliste."),
    'Q244971': ("Le Voyage dans la Lune", ['science-fiction', 'fantastique'],
        "Des astronomes s'envolent vers la Lune dans un obus tiré par un canon géant, et y "
        "rencontrent les Sélénites."),
    'Q2563734': ("Le Voyage à travers l'impossible", ['science-fiction'],
        "Les membres de l'Institut de géographie incohérente voyagent en train, en "
        "sous-marin et en machine volante, jusqu'au Soleil."),
    'Q959124': ("À la conquête du pôle", ['aventure', 'fantastique'],
        "Une expédition gagne le pôle Nord en aéroplane, et y affronte le géant des neiges."),
    'Q4515148': ("Les Quatre Cents Farces du diable", ['fantastique', 'comédie'],
        "Un ingénieur pactise avec le diable pour voyager à toute vitesse, jusqu'au jour où "
        "celui-ci vient réclamer son dû."),
    'Q1995323': ("Le Royaume des fées", ['fantastique', 'conte'],
        "Le prince Bel-Azor part délivrer la princesse Azurine, enlevée par une sorcière, "
        "jusqu'au fond des mers."),
    'Q2071862': ("Barbe-Bleue", ['conte'],
        "D'après Perrault : la jeune épouse de Barbe-Bleue ouvre la porte interdite."),
    'Q2117418': ("Cendrillon", ['conte'],
        "Le conte de Perrault en quelques tableaux : la marraine, le bal, la pantoufle."),
    'Q1851504': ("L'Homme à la tête en caoutchouc", ['comédie', 'fantastique'],
        "Un savant gonfle avec un soufflet une tête posée sur sa table, jusqu'à l'explosion."),
    'Q1140961': ("L'Éclipse du soleil en pleine lune", ['comédie', 'fantastique'],
        "Un professeur d'astronomie et ses élèves observent une éclipse, où le Soleil et la "
        "Lune se rencontrent en personne."),
    'Q3224944': ("Le Mélomane", ['comédie', 'fantastique'],
        "Un chef d'orchestre écrit une portée sur des fils télégraphiques, en y lançant ses "
        "propres têtes en guise de notes."),
    'Q1455089': ("L'Auberge ensorcelée", ['comédie', 'fantastique'],
        "Un voyageur arrivé à l'auberge voit ses vêtements et ses meubles lui échapper."),
    'Q1319849': ("Le Chaudron infernal", ['fantastique', 'horreur'],
        "Un démon jette trois victimes dans un chaudron, d'où elles ressortent en fantômes."),
    'Q16654396': ("Le Spectre rouge", ['fantastique'],
        "Dans une grotte infernale, un démon multiplie les tours de magie, contrarié par "
        "une bonne fée."),
    'Q94748': ("Fantasmagorie", ['animation'],
        "Un petit bonhomme dessiné à la craie traverse une suite de métamorphoses. L'un des "
        "premiers dessins animés."),
    'Q470329': ("Le Vol du grand rapide", ['western', 'aventure'],
        "Des bandits attaquent un train, dévalisent les voyageurs et sont poursuivis. L'un "
        "des premiers westerns."),
    'Q3022144': ("Taris, roi de l'eau", ['documentaire'],
        "Portrait du champion de natation Jean Taris, filmé jusque sous l'eau."),
    'Q761952': ("L'Arrivée d'un train en gare de La Ciotat", ['documentaire'],
        "Un train entre en gare de La Ciotat, et les voyageurs descendent sur le quai."),
    'Q1198333': ("L'Arroseur arrosé", ['comédie'],
        "Un jardinier arrose les allées ; un garçon marche sur le tuyau. La première "
        "fiction comique du cinéma."),
    'Q8665': ("La Sortie de l'usine Lumière à Lyon", ['documentaire'],
        "Les ouvrières et les ouvriers quittent l'usine Lumière, à Lyon-Monplaisir."),
    'Q797978': ("Le Repas de bébé", ['documentaire'],
        "Auguste Lumière, son épouse et leur fille prennent leur repas au jardin."),
}


def minutes(duree):
    montant, unite = duree[0]
    valeur = float(montant)
    if unite == 'Q11574':  # secondes
        return max(1, round(valeur / 60))
    return round(valeur)


def main():
    brut = json.loads((ICI / 'wikidata-brut.json').read_text())
    films = []
    for b in brut:
        titre, genres, resume = TEXTES[b['qid']]
        realisation = [nom for nom, _ in b['real']] or ['Louis Lumière', 'Auguste Lumière']
        c = b.get('commons') or {}
        affiche = None
        if c.get('url'):
            affiche = {'url': c['url'], 'licence': c['licence'],
                       'credit': c['credit'] or 'inconnu', 'source': c['page']}
        films.append({'titre': titre, 'annee': int(b['annee']),
                      'realisation': realisation, 'duree': minutes(b['duree']),
                      'genres': genres, 'resume': resume, 'affiche': affiche,
                      'wikidata': b['qid']})
    # longs métrages d'abord, puis par année
    films.sort(key=lambda f: (f['duree'] < 40, f['annee'], f['titre']))
    for i, f in enumerate(films, start=1):
        f['id'] = i
    films = [{'id': f.pop('id'), **f} for f in films]
    (ICI.parent / 'data' / 'films.json').write_text(
        json.dumps(films, ensure_ascii=False, indent=2) + '\n')
    print(f'{len(films)} films écrits dans data/films.json')


if __name__ == '__main__':
    main()
