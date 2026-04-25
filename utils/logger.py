import logging
import logging.handlers
import json

class CustomJsonFormatter(logging.Formatter):
    def format(self, record):
        log_record = self._create_log_record(record)
        return json.dumps(log_record)

    def _create_log_record(self, record):
        # Custom fields can be added here
        return {
            'level': record.levelname,
            'message': record.getMessage(),
            'timestamp': self.formatTime(record),
            'user': record.user if hasattr(record, 'user') else 'unknown',
            'funcName': record.funcName,
            'filename': record.filename,
            'lineno': record.lineno,
        }

def setup_logger():
    logger = logging.getLogger('JsonLogger')
    logger.setLevel(logging.DEBUG)

    # Console handler
    console_handler = logging.StreamHandler()
    console_handler.setLevel(logging.DEBUG)
    console_handler.setFormatter(CustomJsonFormatter())
    logger.addHandler(console_handler)

    # File handler with rotation
    file_handler = logging.handlers.RotatingFileHandler(
        'app.log', maxBytes=5*1024*1024, backupCount=5)
    file_handler.setLevel(logging.DEBUG)
    file_handler.setFormatter(CustomJsonFormatter())
    logger.addHandler(file_handler)

    # Attach current user
    logger.user = 'xhovon'

    return logger

logger = setup_logger()

if __name__ == '__main__':
    logger.info('Logger initialized!')
    
