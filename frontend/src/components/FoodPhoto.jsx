import { useState } from 'react';
import { foodSlug } from '../utils/format.js';

// Looks for /food/<slug>.jpg (then .png, .webp, .jpeg, .svg) inside frontend/public/food/.
// Example: "Veg Puff" -> public/food/veg-puff.jpg. Real photos win over the built-in .svg illustrations.
// Nothing found -> flat colour tile with the initial.
const EXTS = ['jpg', 'png', 'webp', 'jpeg', 'svg'];

export default function FoodPhoto({ food, className = '' }) {
  const slug = foodSlug(food.name);
  const [i, setI] = useState(0);
  if (i >= EXTS.length) {
    return <div className={`photo photo-fallback cat-${food.category} ${className}`} aria-hidden="true"><span>{food.name.charAt(0)}</span></div>;
  }
  return (
    <img key={slug + i} className={`photo ${className}`} src={`/food/${slug}.${EXTS[i]}`} alt={food.name}
      loading="lazy" onError={() => setI(i + 1)} />
  );
}
