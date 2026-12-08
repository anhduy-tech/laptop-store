package com.lapstore;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

import org.junit.jupiter.api.Test;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.core.importer.ImportOption;

/** Khóa luật phụ thuộc: controller (web) chỉ gọi service, không đụng repository hay entity. */
class ArchitectureTest {
    private final JavaClasses classes = new ClassFileImporter()
            .withImportOption(ImportOption.Predefined.DO_NOT_INCLUDE_TESTS)
            .importPackages("com.lapstore");

    @Test
    void webDoesNotDependOnRepositories() {
        noClasses().that().resideInAPackage("com.lapstore.web..")
                .should().dependOnClassesThat().resideInAPackage("..repo..")
                .check(classes);
    }

    @Test
    void webDoesNotDependOnEntities() {
        noClasses().that().resideInAPackage("com.lapstore.web..")
                .should().dependOnClassesThat().resideInAPackage("com.lapstore..domain..")
                .check(classes);
    }

    @Test
    void servicesDoNotDependOnWeb() {
        noClasses().that().resideInAPackage("..service..")
                .should().dependOnClassesThat().resideInAPackage("com.lapstore.web..")
                .check(classes);
    }
}
