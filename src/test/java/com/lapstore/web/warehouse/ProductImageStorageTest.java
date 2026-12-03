package com.lapstore.web.warehouse;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.nio.file.Files;
import java.nio.file.Path;

import javax.imageio.ImageIO;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.mock.web.MockMultipartFile;

import com.lapstore.common.exception.BusinessException;

class ProductImageStorageTest {
    @TempDir
    Path directory;

    @Test
    void storesValidImageAndDeletesOnlyManagedFiles() throws Exception {
        ProductImageStorage storage = new ProductImageStorage(directory.toString());
        String imageUrl = storage.store(new MockMultipartFile("imageFile", "laptop.png", "image/png", pngImage()));
        Path storedFile = directory.resolve(imageUrl.substring(ProductImageStorage.URL_PREFIX.length()));

        assertThat(imageUrl).startsWith(ProductImageStorage.URL_PREFIX).endsWith(".png");
        assertThat(Files.exists(storedFile)).isTrue();
        assertThat(storage.deleteManaged("https://example.com/image.png")).isFalse();
        assertThat(storage.deleteManaged(imageUrl)).isTrue();
        assertThat(Files.exists(storedFile)).isFalse();
    }

    @Test
    void rejectsFilesThatAreNotActuallyImages() {
        ProductImageStorage storage = new ProductImageStorage(directory.toString());
        MockMultipartFile fakeImage = new MockMultipartFile("imageFile", "fake.png", "image/png",
                "not an image".getBytes());

        assertThatThrownBy(() -> storage.store(fakeImage)).isInstanceOf(BusinessException.class);
    }

    private static byte[] pngImage() throws Exception {
        BufferedImage image = new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB);
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        ImageIO.write(image, "png", bytes);
        return bytes.toByteArray();
    }
}
