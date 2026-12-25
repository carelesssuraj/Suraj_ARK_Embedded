
const int potPin = A0;
const int motorPin = 9;

int targetPWM = 0;
int currentPWM = 0;

unsigned long lastRamp = 0;
unsigned long lastPrint = 0;

const int rampInterval = 10;
const int rampStep = 2;

void setup() {
  pinMode(motorPin, OUTPUT);
  analogWrite(motorPin, 0);
  Serial.begin(9600);
}

void loop() {
  int potValue = analogRead(potPin);

  // Convert potentiometer input to PWM
  targetPWM = map(potValue, 0, 1023, 0, 255);

  unsigned long now = millis();

  // Soft start and soft stop
  if (now - lastRamp >= rampInterval) {
    lastRamp = now;

    if (currentPWM < targetPWM) {
      currentPWM = min(currentPWM + rampStep, targetPWM);
    }
    else if (currentPWM > targetPWM) {
      currentPWM = max(currentPWM - rampStep, targetPWM);
    }

    analogWrite(motorPin, currentPWM);
  }

  // Serial monitoring
  if (now - lastPrint >= 250) {
    lastPrint = now;

    Serial.print("Target: ");
    Serial.print(targetPWM * 100.0 / 255.0);

    Serial.print("% | Actual PWM: ");
    Serial.print(currentPWM * 100.0 / 255.0);
    Serial.println("%");
  }
}
