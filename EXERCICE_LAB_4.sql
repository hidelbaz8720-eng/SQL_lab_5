USE bibliotheque;
WITH 

Base_Emprunts AS (
    SELECT 
        MONTH(date_debut) AS mois,
        abonne_id,  
        ouvrage_id   
    FROM EMPRUNT
    WHERE YEAR(date_debut) = 2025
),


Indicateurs_Base AS (
    SELECT 
        mois,
        COUNT(*) AS total_emprunts,
        COUNT(DISTINCT abonne_id) AS abonnes_actifs,
        ROUND(COUNT(*) / COUNT(DISTINCT abonne_id), 2) AS moyenne_par_abonne,
        COUNT(DISTINCT ouvrage_id) AS nb_ouvrages_uniques_mois
    FROM Base_Emprunts
    GROUP BY mois
),

Classement_Ouvrages AS (
    SELECT 
        MONTH(e.date_debut) AS mois,
        o.titre,
        COUNT(*) AS nb_emprunts,
        ROW_NUMBER() OVER (PARTITION BY MONTH(e.date_debut) ORDER BY COUNT(*) DESC, o.titre ASC) AS rang
    FROM EMPRUNT e
    JOIN OUVRAGE o ON e.ouvrage_id = o.id
    WHERE YEAR(e.date_debut) = 2025
    GROUP BY mois, o.id, o.titre
),


Top_Ouvrages_Texte AS (
    SELECT 
        mois,
        GROUP_CONCAT(titre ORDER BY rang SEPARATOR ', ') AS top_3_ouvrages
    FROM Classement_Ouvrages
    WHERE rang <= 3
    GROUP BY mois
),


Stats_Globales AS (
    SELECT COUNT(*) AS total_ouvrages_biblio FROM OUVRAGE
)


SELECT 
    IB.mois,
    IB.total_emprunts,
    IB.abonnes_actifs,
    IB.moyenne_par_abonne,
    ROUND((IB.nb_ouvrages_uniques_mois * 100.0) / SG.total_ouvrages_biblio, 2) AS pct_ouvrages_empruntes,
    COALESCE(TOT.top_3_ouvrages, 'Aucun') AS top_3_titres
FROM Indicateurs_Base IB
LEFT JOIN Top_Ouvrages_Texte TOT ON IB.mois = TOT.mois
CROSS JOIN Stats_Globales SG
ORDER BY IB.mois;