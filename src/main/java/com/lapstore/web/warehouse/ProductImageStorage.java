package com.lapstore.web.warehouse;

import java.awt.image.BufferedImage;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Iterator;
import java.util.UUID;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.lapstore.common.exception.BusinessException;

@Service
class ProductImageStorage {
    static final String URL_PREFIX = "/uploads/products/";
    private static final long MAX_PIXELS = 24_000_000L;
    private final Path directory;

    ProductImageStorage(@Value("${app.product-images.directory:uploads/products}") String directory) {
        this.directory = Path.of(directory).toAbsolutePath().normalize();
    }

    String store(MultipartFile image) throws IOException {
        if (image == null || image.isEmpty())
            throw new BusinessException("Chọn ảnh sản phẩm cần tải lên.");
        if (image.getSize() > 5L * 1024 * 1024)
            throw new BusinessException("Ảnh sản phẩm không được vượt quá 5 MB.");

        String extension = validatedExtension(image);
        String filename = UUID.randomUUID() + "." + extension;
        Files.createDirectories(directory);
        Path target = directory.resolve(filename).normalize();
        if (!target.startsWith(directory))
            throw new IOException("Đường dẫn lưu ảnh không hợp lệ.");
        try (var input = image.getInputStream()) {
            Files.copy(input, target);
        } catch (IOException e) {
            try {
                Files.deleteIfExists(target);
            } catch (IOException cleanupError) {
                e.addSuppressed(cleanupError);
            }
            throw e;
        }
        return URL_PREFIX + filename;
    }

    boolean deleteManaged(String imageUrl) throws IOException {
        Path image = managedPath(imageUrl);
        return image != null && Files.deleteIfExists(image);
    }

    private Path managedPath(String imageUrl) {
        if (imageUrl == null || !imageUrl.startsWith(URL_PREFIX))
            return null;
        String filename = imageUrl.substring(URL_PREFIX.length());
        if (!filename.matches("[0-9a-fA-F-]{36}\\.(jpg|png|gif)"))
            return null;
        Path image = directory.resolve(filename).normalize();
        if (!image.startsWith(directory) || !image.getParent().equals(directory))
            return null;
        return image;
    }

    private static String validatedExtension(MultipartFile image) throws IOException {
        try (var source = image.getInputStream();
                ImageInputStream input = ImageIO.createImageInputStream(source)) {
            if (input == null)
                throw new BusinessException("File tải lên không phải ảnh JPEG, PNG hoặc GIF hợp lệ.");
            Iterator<ImageReader> readers = ImageIO.getImageReaders(input);
            if (!readers.hasNext())
                throw new BusinessException("Chỉ chấp nhận ảnh JPEG, PNG hoặc GIF.");
            ImageReader reader = readers.next();
            try {
                reader.setInput(input, true, true);
                String format = reader.getFormatName().toLowerCase(java.util.Locale.ROOT);
                String extension = switch (format) {
                    case "jpeg", "jpg" -> "jpg";
                    case "png" -> "png";
                    case "gif" -> "gif";
                    default -> throw new BusinessException("Chỉ chấp nhận ảnh JPEG, PNG hoặc GIF.");
                };
                int width = reader.getWidth(0);
                int height = reader.getHeight(0);
                if (width < 1 || height < 1 || (long) width * height > MAX_PIXELS)
                    throw new BusinessException("Kích thước ảnh không hợp lệ hoặc vượt quá giới hạn.");
                BufferedImage decoded = reader.read(0);
                if (decoded == null)
                    throw new BusinessException("Không thể đọc nội dung ảnh đã chọn.");
                return extension;
            } finally {
                reader.dispose();
            }
        }
    }
}
