-- GetAllEateryReviews procedure stored in Cloud SQL database (called in reviews.php)

USE hoospick;

DELIMITER //
  CREATE PROCEDURE GetAllEateryReviews (
    current_reviewer VARCHAR(50)
    CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci
  )
  BEGIN
    SELECT eatery_ID,
      CASE WHEN anonymity = 1 AND reviewer <> current_reviewer
        THEN 'Anonymous'
        ELSE reviewer
      END AS reviewer,
      reviewer AS review_key,
      rating, comments, anonymity, date
    FROM Review
    ORDER BY date DESC;
  END //
  DELIMITER ;
