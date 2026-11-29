package mobile;

import io.appium.java_client.AppiumDriver;
import io.appium.java_client.ios.IOSDriver;
import io.appium.java_client.ios.options.XCUITestOptions;
import java.net.MalformedURLException;
import java.time.Duration;

final class DeviceSession implements AutoCloseable {
    final AppiumDriver driver;

    DeviceSession(MobileConfig config) throws MalformedURLException {
        var options = new XCUITestOptions()
            .setDeviceName(config.deviceName()).setUdid(config.udid());
        if (!config.appPath().isBlank()) {
            options.setApp(config.appPath());
        } else {
            options.setBundleId("com.apple.Preferences");
        }
        driver = new IOSDriver(config.server().toURL(), options);
        driver.manage().timeouts().implicitlyWait(Duration.ZERO);
    }

    @Override public void close() { driver.quit(); }
}
