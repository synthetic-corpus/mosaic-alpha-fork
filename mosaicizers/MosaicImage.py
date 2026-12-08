import io
import os
import hashlib
from PIL import Image
from ProgressCounter import ProgressCounter


class MosaicImage:
    def __init__(self, original_img: Image.Image, tile_size=50,
                 file_name: str = ''):
        self.image = Image.new(original_img.mode, original_img.size)
        self.x_tile_count = int(original_img.size[0] / tile_size)
        self.y_tile_count = int(original_img.size[1] / tile_size)
        self.total_tiles = self.x_tile_count * self.y_tile_count
        self.tile_size = tile_size
        self.file_name = file_name

    def add_tile(self, tile, coords):
        """tile is either a tile image or a flat list of RGB pixels."""
        if not isinstance(tile, Image.Image):
            img = Image.new('RGB', (self.tile_size, self.tile_size))
            img.putdata(tile)
            tile = img
        self.image.paste(tile, coords)

    def save(self, output_dir='/mnt/ebs/mosaics', suffix='', filename=None):
        """
        Saves the image as a .jpeg.

        When self.file_name is empty, the file is named with the image's
        MD5 hash plus suffix. Otherwise it is named self.file_name plus
        suffix. A filename argument overrides self.file_name.
        """

        # Ensure the output directory exists
        os.makedirs(output_dir, exist_ok=True)

        # Convert image to bytes so we can hash it and write the file
        img_byte_arr = io.BytesIO()
        self.image.save(img_byte_arr, format='JPEG')
        img_bytes = img_byte_arr.getvalue()

        if filename is None:
            filename = self.file_name
        if not filename:
            md5_hash = hashlib.md5(img_bytes).hexdigest()
            out_name = f"{md5_hash}{suffix}.jpeg"
        else:
            out_name = f"{filename}{suffix}.jpeg"

        final_path = os.path.join(output_dir, out_name)

        with open(final_path, "wb") as f:
            f.write(img_bytes)

        print(f"Mosaic saved to: {final_path}")
        return final_path

    def assemble(self, result_queue, large_tiles,
                 worker_count):
        """
        Monitors the result_queue and assembles the image in real-time.
        Replaces the standalone build_mosaic function.
        """
        print('\nAssembling mosaic blocks...')
        progress = ProgressCounter(self.total_tiles)
        active_workers = worker_count
        EOQ_VALUE = None  # Sentinel value to indicate end of queue

        while active_workers > 0:
            try:
                img_coords, best_fit_tile_index = result_queue.get()

                if img_coords == EOQ_VALUE:
                    active_workers -= 1
                else:
                    self.add_tile(large_tiles[best_fit_tile_index],
                                  img_coords)
                    progress.update()
            except KeyboardInterrupt:
                print('\nInterrupt detected, saving progress...')
                break
