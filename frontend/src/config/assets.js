// Central asset registry. Every graphic/video used by the site is resolved here.
//
// Resolution order for each asset:
//   1. Explicit full URL    -> VITE_ASSET_<KEY> in .env.local   (paste any URL you like)
//   2. Cloudinary           -> VITE_CLOUDINARY_CLOUD_NAME + the asset's public id
//   3. Local fallback       -> file in /public (images only)
//
// `npm run upload-assets` uploads everything and writes .env.local for you.

const CLOUD = import.meta.env.VITE_CLOUDINARY_CLOUD_NAME;
const FOLDER = import.meta.env.VITE_CLOUDINARY_FOLDER || 'ecell';

const cdn = (type, publicId, transform, ext = '') =>
  `https://res.cloudinary.com/${CLOUD}/${type}/upload/${transform}/${FOLDER}/${publicId}${ext}`;

const resolve = (key, { type, id, ext, local }) => {
  const override = import.meta.env[`VITE_ASSET_${key}`];
  if (override) return override;
  if (CLOUD) {
    return type === 'video'
      ? cdn('video', id, 'q_auto', ext)
      : cdn('image', id, 'f_auto,q_auto', ext);
  }
  return local;
};

// id = public id inside the Cloudinary folder (must match scripts/upload-assets.mjs)
export const assets = {
  logo: resolve('LOGO', { type: 'image', id: 'logo', ext: '.png', local: '/logo.png' }),
  backdropNightImage: resolve('BACKDROP_NIGHT_IMAGE', {
    type: 'image', id: 'backdrop_night_image', ext: '.png', local: '/Moonlit%20Temple%20Garden%20at%20Night%20(1).png',
  }),
  backdropDayImage: resolve('BACKDROP_DAY_IMAGE', {
    type: 'image', id: 'backdrop_day_image', ext: '.png', local: '/Red%20and%20White%20Garden%20Courtyard.png',
  }),
  backdropNightVideo: resolve('BACKDROP_NIGHT_VIDEO', {
    type: 'video', id: 'backdrop_night_video', ext: '.mp4', local: '/NIGHT_BACKDROP_4k.mp4',
  }),
  backdropDayVideo: resolve('BACKDROP_DAY_VIDEO', {
    type: 'video', id: 'backdrop_day_video', ext: '.mp4', local: '/finalise_web_backdrop_4k.mp4',
  }),
};

export default assets;
