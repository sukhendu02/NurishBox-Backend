export const calculateDistanceKm = (
  lat1,
  lon1,
  lat2,
  lon2
) => {
  const R = 6371; // Earth radius in KM

  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLon = ((lon2 - lon1) * Math.PI) / 180;

  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLon / 2) ** 2;

  const c = 2 * Math.atan2(
    Math.sqrt(a),
    Math.sqrt(1 - a)
  );

  return Number((R * c).toFixed(2));
};

const lat1 = 23.239102;
  const lon1 = 77.441538
  const lat2 = 23.182104
  const lon2 = 77.455792

const distance = calculateDistanceKm(lat1,lon1, lat2,lon2) 
console.log(distance)
