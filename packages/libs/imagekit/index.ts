import ImageKit from "imagekit";

export const imagekit = new ImageKit({
    publicKey : process.env.IMAGEKIT_PUBLIC_KEY!,
    privateKey : process.env.IMAGEKIT_SECRET_KEY!,
    urlEndpoint : "https://ik.imagekit.io/w0u6hpsr7q/rakib13x/"
});