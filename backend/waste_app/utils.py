#category of classified waste
RECYCLABLE = ['cardboard_box','can','plastic_bottle_cap','plastic_bottle','reuseable_paper']
NON_RECYCLABLE = ['plastic_bag','scrap_paper','stick','plastic_cup','snack_bag','plastic_box','straw','plastic_cup_lid','scrap_plastic','cardboard_bowl','plastic_cultery']
HAZARDOUS = ['battery','chemical_spray_can','chemical_plastic_bottle','chemical_plastic_gallon','light_bulb','paint_bucket']

#points assigned to each waste type
WASTE_POINTS = {
    'cardboard_box': 1, 'can': 2, 'plastic_bottle_cap': 3, 'plastic_bottle': 4, 'reuseable_paper': 1,
    'plastic_bag': 5, 'scrap_paper': 2, 'stick': 1, 'plastic_cup': 3, 'snack_bag': 4, 'plastic_box': 3,
    'straw': 2, 'plastic_cup_lid': 2, 'scrap_plastic': 5, 'cardboard_bowl': 1, 'plastic_cultery': 2,
    'battery': 10, 'chemical_spray_can': 8, 'chemical_plastic_bottle': 8, 'chemical_plastic_gallon': 8,
    'light_bulb': 7, 'paint_bucket': 6
}

from ultralytics import YOLO
import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARENT_DIR = os.path.dirname(BASE_DIR)

MODEL_PATH = os.path.join(PARENT_DIR, "weights", "best.pt")

model = YOLO(MODEL_PATH)

def evaluate_waste(image_path):
    results = model.predict(source=image_path, conf=0.2 , save=True,  project=os.path.join(BASE_DIR, "detections"))
    detections = []

    results[0].save_dir + "/" + os.path.basename(image_path)

    for r in results:
        for box in r.boxes:
            cls = model.names[int(box.cls[0])]
            detections.append(cls)

    category_count = {'recyclable':0, 'non_recyclable':0, 'hazardous':0}
    total_points = 0

    for obj in detections:
        if obj in RECYCLABLE:
            category = 'recyclable'
        elif obj in NON_RECYCLABLE:
            category = 'non_recyclable'
        elif obj in HAZARDOUS:
            category = 'hazardous'
        else:
            continue
        category_count[category] += 1
        total_points += WASTE_POINTS.get(obj, 0)

    total_items = sum(category_count.values())
    category_percent = {k: (v/total_items)*100 if total_items else 0 for k,v in category_count.items()}

    return {"points": total_points, "category_percent": category_percent, "detections": detections}



def calculate_cleanliness_score(original_metrics, cleaned_metrics):
    original_points = original_metrics['points']
    cleaned_points = cleaned_metrics['points']
    if cleaned_points >= original_points:
        return 0
 
    score_left = original_points - cleaned_points

    return round(score_left, 2)
