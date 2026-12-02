;--------------------------------------------------------
; COMPREDE
; Version: 1.0.0
; Author: @CarolinaReaper0
;
; Comando: COMPREDE
; Calcula automaticamente a extensão total de vias contidas dentro de cada bacia e insere o resultado diretamente no desenho.
;
; Licença: MIT
; https://github.com/CarolinaReaper0/COMPREDE/
;--------------------------------------------------------
(vl-load-com)

(defun get-centroid (ent / data pts)
  ;; Compute centroid as average of vertices
  (setq pts '())
  (setq data (entget ent))
  (foreach d data
    (if (= (car d) 10)
      (setq pts (cons (cdr d) pts))
    )
  )
  (if pts
    (list
      (/ (apply '+ (mapcar 'car pts)) (float (length pts)))
      (/ (apply '+ (mapcar 'cadr pts)) (float (length pts)))
    )
  )
)

(defun point-in-poly (pt polyEnt / data polyPts inside j pi pj)
  ;; Ray-casting algorithm with properly localized variables
  (setq polyPts '())
  (setq data (entget polyEnt))
  (foreach d data
    (if (= (car d) 10)
      (setq polyPts (append polyPts (list (cdr d))))
    )
  )
  (setq inside nil)
  (if polyPts
    (progn
      (setq j (1- (length polyPts)))
      (repeat (length polyPts)
        (setq pi (nth j polyPts))
        (setq j (rem (1+ j) (length polyPts)))
        (setq pj (nth j polyPts))
        (if (and
              (<= (cadr pt) (max (cadr pi) (cadr pj)))
              (>  (cadr pt) (min (cadr pi) (cadr pj)))
              (<  (car pt)
                  (+ (car pi)
                     (* (- (car pj) (car pi))
                        (/ (- (cadr pt) (cadr pi))
                           (- (cadr pj) (cadr pi)))))))
          (setq inside (not inside))
        )
      )
    )
  )
  inside
)

(defun line-length (p1 p2)
  (distance p1 p2)
)

(defun midpoint (p1 p2)
  (list (/ (+ (car p1) (car p2)) 2.0)
        (/ (+ (cadr p1) (cadr p2)) 2.0))
)

;; Helper to chunk a flat list into 3-item sublists (points)
(defun chunk-list (lst / res)
  (while (>= (length lst) 3)
    (setq res (cons (list (car lst) (cadr lst) (caddr lst)) res))
    (setq lst (cdddr lst))
  )
  (reverse res)
)

(defun c:COMPREDE ( / basinsSS streetsSS b basin total i street p1 p2 rawInters inters pts j segP1 segP2 mid basinCentroid)
  (prompt "\nCalculating street extension inside all basins...")
  (setq basinsSS (ssget "X" '((0 . "*POLYLINE") (8 . "Divisão-bacia"))))
  (setq streetsSS (ssget "X" '((0 . "LINE"))))
  
  (if (and basinsSS streetsSS)
    (progn
      (setq b 0)
      (while (< b (sslength basinsSS))
        (setq basin (ssname basinsSS b))
        (setq total 0.0 i 0)
        
        (while (< i (sslength streetsSS))
          (setq street (ssname streetsSS i))
          (setq p1 (cdr (assoc 10 (entget street))))
          (setq p2 (cdr (assoc 11 (entget street))))
          
          ;; Get intersections (returns a flat list: (x y z x y z...))
          (setq rawInters (vlax-invoke (vlax-ename->vla-object street)
                                       'IntersectWith
                                       (vlax-ename->vla-object basin)
                                       acExtendNone))
          
          ;; Convert flat list into proper point coordinate sublists
          (setq inters (chunk-list rawInters))
          
          (if (or (null inters) (= (length inters) 0))
            ;; No intersections: test midpoint
            (if (point-in-poly (midpoint p1 p2) basin)
              (setq total (+ total (line-length p1 p2)))
            )
            ;; Intersections exist: split into segments
            (progn
              ;; Build list of endpoints + structured intersections
              (setq pts (append (list p1 p2) inters))
              
              ;; Sort points along line relative to p1
              (setq pts (vl-sort pts
                                 '(lambda (a b)
                                    (< (distance p1 a) (distance p1 b)))))
              
              ;; Build segments and evaluate
              (setq j 0)
              (while (< j (1- (length pts)))
                (setq segP1 (nth j pts))
                (setq segP2 (nth (1+ j) pts))
                (setq mid (midpoint segP1 segP2))
                (if (point-in-poly mid basin)
                  (setq total (+ total (line-length segP1 segP2)))
                )
                (setq j (1+ j))
              )
            )
          )
          (setq i (1+ i))
        )
        
        ;; Write result at basin centroid
        (setq basinCentroid (get-centroid basin))
        (if basinCentroid
          (command "TEXT" "J" "MC" basinCentroid 5.0 0
                   (strcat "Extensão: " (rtos total 2 2)))
        )
        (prompt (strcat "\nBasin " (itoa (1+ b)) ": street extension = "
                        (rtos total 2 2)))
        (setq b (1+ b))
      )
    )
    (prompt "\nNo basins (layer 'Divisão-bacia') or lines found.")
  )
  (princ)
)

(prompt "\nCOMPREDE loaded successfully. Run with the command COMPREDE.")
(princ)